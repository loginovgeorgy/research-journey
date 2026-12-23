import sys
from pathlib import Path

import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from anisotropy.media import TransverselyIsotropic, thomsen_stiffness
from raytrace.bending import Isotropic, Plane, trace

DIRECTIONS = np.array([[0.0, 0, 1], [1, 0, 0], [1, 0, 1], [0.3, -0.8, 0.2], [-2, 1, -5]])


def test_no_anisotropy_is_isotropic():
    medium = TransverselyIsotropic(3000, 1700)
    for wave, velocity in (('qP', 3000), ('qSV', 1700), ('SH', 1700)):
        t, p = TransverselyIsotropic(3000, 1700, wave=wave).time_and_slowness(100 * DIRECTIONS)
        t0, p0 = Isotropic(velocity).time_and_slowness(100 * DIRECTIONS)
        np.testing.assert_allclose(t, t0, rtol=1e-9)
        np.testing.assert_allclose(p, p0, rtol=1e-5, atol=1e-10)
    assert medium.wave == 'qP'


@pytest.mark.parametrize('wave, horizontal, vertical, params', [
    ('qP', 3000 * np.sqrt(1.4), 3000, dict(epsilon=0.2, delta=0.2)),     # elliptical
    ('SH', 1700 * np.sqrt(1.3), 1700, dict(gamma=0.15)),
])
def test_elliptical_wavefronts(wave, horizontal, vertical, params):
    r = 100 * DIRECTIONS
    exact = np.sqrt((r[:, 0] ** 2 + r[:, 1] ** 2) / horizontal ** 2 + r[:, 2] ** 2 / vertical ** 2)
    t, _ = TransverselyIsotropic(3000, 1700, wave=wave, **params).time_and_slowness(r)
    np.testing.assert_allclose(t, exact, rtol=1e-9)


def test_phase_velocity_matches_christoffel_eigenvalues():
    medium = TransverselyIsotropic(3000, 1500, 0.25, 0.05, 0.1, tilt=0.4, azimuth=1.1)
    c = thomsen_stiffness(3000, 1500, 0.25, 0.05, 0.1)
    voigt = [[0, 5, 4], [5, 1, 3], [4, 3, 2]]
    q = medium._rotation
    for n in DIRECTIONS / np.linalg.norm(DIRECTIONS, axis=1)[:, None]:
        m = q.T @ n
        gamma = np.array([[sum(c[voigt[i][j]][voigt[k][l]] * m[j] * m[l]
                               for j in range(3) for l in range(3)) for k in range(3)]
                          for i in range(3)])
        exact = np.sqrt(np.linalg.eigvalsh(gamma))
        assert medium.phase_velocity(n)[0] == pytest.approx(exact[2], rel=1e-9)


def test_slowness_is_the_gradient_of_time():
    medium = TransverselyIsotropic(3000, 1500, 0.25, 0.05, 0.1, tilt=0.3, azimuth=0.5)
    r = np.array([120.0, -40, 90])
    _, p = medium.time_and_slowness(r)
    for i in range(3):
        d = np.eye(3)[i] * 0.01
        up, down = medium.time_and_slowness(r + d)[0], medium.time_and_slowness(r - d)[0]
        assert p[0, i] == pytest.approx((up - down)[0] / 0.02, rel=1e-5)


def test_ray_obeys_snell_law_with_anisotropy():
    layers = [TransverselyIsotropic(2500, 1300, 0.2, 0.1),
              TransverselyIsotropic(3500, 2000, 0.1, 0.05)]
    ray = trace((0, 0, 0), (300, 100, 400), [Plane(200)], layers)
    # horizontal slowness is continuous across a flat interface
    np.testing.assert_allclose(ray.slowness[0, :2], ray.slowness[1, :2], atol=1e-8)
