import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import separation as sep
import vti

RHO = 2500.0
THETA = np.linspace(0, np.pi / 2, 19)


def test_isotropic_limit():
    waves = vti.exact(vti.isotropic(4000, 2000, RHO), RHO, THETA)
    for wave, speed in (('qP', 4000), ('qSV', 2000), ('SH', 2000)):
        velocity, ray, _ = waves[wave]
        np.testing.assert_allclose(velocity, speed)
        np.testing.assert_allclose(np.linalg.norm(ray, axis=1), speed)


def test_ray_projected_on_the_normal_is_the_phase_velocity():
    m = vti.perturb(vti.isotropic(5000, 2000, RHO), a=20, l=-10, n=15)
    normal = np.stack([np.sin(THETA), np.cos(THETA)], axis=1)
    for wave, (velocity, ray, _) in vti.exact(m, RHO, THETA).items():
        np.testing.assert_allclose((ray * normal).sum(axis=1), velocity)


def test_approximation_improves_as_anisotropy_weakens():
    error = []
    for percent in (20, 5):
        m = vti.perturb(vti.isotropic(5000, 2000, RHO), a=percent, l=-percent, n=percent)
        truth, approx = vti.exact(m, RHO, THETA), vti.weak_anisotropy(m, RHO, THETA)
        error.append(np.abs(truth['qP'][0] - approx['qP'][0]).max())
    assert error[1] < error[0] / 3


def test_effective_velocity_in_an_isotropic_medium():
    v = vti.effective_velocity(vti.isotropic(4000, 2000, RHO), RHO, 'qP', 500.0, np.linspace(0, 2000, 20))
    np.testing.assert_allclose(v, 4000)


def test_rotation_separates_orthogonal_waves():
    _, u, p, s = sep.record(noise=0.0)
    axes = sep.covariance_axes(u)
    assert sep.purity(p @ axes) > 0.999 and sep.purity(s @ axes) > 0.999
    assert sep.purity(s) < 0.7
