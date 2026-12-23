import sys
from pathlib import Path

import numpy as np
import pytest
from scipy.optimize import minimize_scalar

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from raytrace.bending import Isotropic, Plane, layer_of, trace
from raytrace.location import locate, times_and_gradients

LAYERS = [Isotropic(2000.0), Isotropic(3500.0), Isotropic(2500.0)]
FLAT = [Plane(100.0), Plane(250.0)]


def test_homogeneous_layer_gives_a_straight_ray():
    ray = trace((0, 0, 10), (30, 40, 60), FLAT, LAYERS)
    assert ray.layers == [0]
    assert ray.time == pytest.approx(np.sqrt(30 ** 2 + 40 ** 2 + 50 ** 2) / 2000)


def test_snell_law_at_flat_interfaces():
    ray = trace((0, 0, 20), (400, 100, 330), FLAT, LAYERS)
    assert ray.layers == [0, 1, 2]
    horizontal = ray.slowness[:, :2]
    np.testing.assert_allclose(horizontal[1:], horizontal[:-1], atol=1e-7)


def test_one_dipping_interface_against_a_direct_search():
    plane = Plane(150.0, dip_x=0.3)
    source, receiver = np.array([0.0, 0, 0]), np.array([300.0, 0, 400])

    def time(x):
        p = np.array([x, 0, plane.z(x, 0)])
        return np.linalg.norm(p - source) / 2000 + np.linalg.norm(receiver - p) / 3500

    best = minimize_scalar(time, bounds=(-500, 800), method='bounded', options={'xatol': 1e-9})
    assert trace(source, receiver, [plane], LAYERS[:2]).time == pytest.approx(best.fun, rel=1e-9)


def test_ray_is_the_same_in_both_directions():
    planes = [Plane(100, 0.1, -0.05), Plane(250, -0.1, 0.1)]
    a = trace((0, 0, 0), (300, 200, 400), planes, LAYERS)
    b = trace((300, 200, 400), (0, 0, 0), planes, LAYERS)
    assert a.time == pytest.approx(b.time, rel=1e-9)
    assert a.layers == b.layers[::-1]
    assert layer_of((300, 200, 400), planes) == 2


def test_time_derivative_by_source_position():
    source = np.array([200.0, 50, 320])
    receivers = [(0.0, 0, 30)]
    models = {'P': LAYERS}
    _, g = times_and_gradients(source, receivers, FLAT, models)
    for i in range(3):
        shift = np.eye(3)[i] * 0.1
        up = times_and_gradients(source + shift, receivers, FLAT, models)[0]
        down = times_and_gradients(source - shift, receivers, FLAT, models)[0]
        assert g[0, i] == pytest.approx((up - down)[0] / 0.2, rel=1e-4)


def test_location_from_exact_times():
    models = {'P': LAYERS, 'S': [Isotropic(v.velocity / 1.8) for v in LAYERS]}
    receivers = [(0, 0, z) for z in (40, 120, 200)] + [(500, 100, z) for z in (40, 120, 200)]
    source = np.array([220.0, 180, 300])
    times, _ = times_and_gradients(source, receivers, FLAT, models)
    position, origin, rms = locate(times + 0.3, receivers, FLAT, models, start=[100.0, 50, 150])
    np.testing.assert_allclose(position, source, atol=0.1)
    assert origin == pytest.approx(0.3, abs=1e-4) and rms < 1e-6
