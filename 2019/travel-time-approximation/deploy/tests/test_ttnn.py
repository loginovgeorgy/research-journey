import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from ttnn import imaging, models, network
from ttnn.eikonal import solve


def analytic(n, h, source, v):
    z, x = np.mgrid[0:n, 0:n]
    return np.hypot(z - source[0], x - source[1]) * h / v


def test_eikonal_converges_to_straight_rays_in_a_constant_medium():
    errors = []
    for n, h, radius in ((101, 10.0, 5), (201, 5.0, 10)):
        k = (n - 1) // 100
        sources = [(0, 0), (50 * k, 70 * k)]
        t = solve(np.full((n, n), 2000.0), sources, h, init_radius=radius)
        errors.append(max(np.abs(t[i] - analytic(n, h, s, 2000.0)).max() for i, s in enumerate(sources)))
    assert errors[0] < 0.006        # first-order scheme, 1 km grid with 10 m step
    assert errors[1] < 0.65 * errors[0]


def test_eikonal_is_reciprocal():
    v = models.laterally_inhomogeneous(81)
    a, b = (0, 10), (60, 70)
    t = solve(v, [a, b], 10.0)
    assert abs(t[0][b] - t[1][a]) < 0.003


def test_head_wave_beats_the_direct_wave():
    v = np.full((61, 201), 1500.0)
    v[20:] = 4000.0
    t = solve(v, [(0, 0)], 10.0)[0]
    assert t[0, 200] < 2000 / 1500 - 0.3


def test_network_learns_a_homogeneous_table():
    sx, sz = np.meshgrid(np.linspace(0, 2000, 21), np.linspace(100, 2000, 20))
    x = network.features(sx.ravel()[:, None], sz.ravel()[:, None],
                         np.linspace(0, 2000, 41)[None, :], network.FEATURES_1D)
    y = x[..., 0] / 3000
    net = network.fit(network.TravelTimeNet(network.FEATURES_1D, 8), x, y, iterations=400)
    assert np.abs(net.predict(x) - y.ravel()).mean() < 0.001
    assert net.n_params == 33


def test_stack_finds_the_true_node():
    rec = np.linspace(0, 2000, 51)
    nodes = np.array([[x, z] for x in (600, 1000, 1400) for z in (800, 1200, 1600)], float)
    tables = np.hypot(nodes[:, :1] - rec, nodes[:, 1:]) / 3000
    u = imaging.record(tables[4], noise=0.05)
    assert imaging.stack(u, tables).argmax() == 4
