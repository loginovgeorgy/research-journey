import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import christoffel as ch

NORMALS = ch.directions(40, 41)


def test_solvers_agree_and_solve_the_eigenproblem():
    gamma = ch.christoffel(ch.C_2014, NORMALS)
    reference = np.linalg.eigh(gamma)[0]
    for solver in ch.SOLVERS.values():
        values, vectors = solver(gamma)
        np.testing.assert_allclose(values, reference, rtol=1e-9)
        residual = gamma @ vectors - vectors * values[:, None, :]
        assert np.abs(residual).max() < 1e-5


def test_along_the_symmetry_axis():
    phase, _, group = ch.velocities(ch.C_2014, np.array([[0.0, 0, 1]]))
    np.testing.assert_allclose(phase[0], [1.5, 1.5, 2.2], rtol=1e-9)
    np.testing.assert_allclose(np.abs(group[0, 2]), [1.5, 1.5, 2.2], rtol=1e-9)


def test_group_velocity_is_the_gradient_of_the_phase_slowness():
    # v(k) = |k| V(k/|k|) has the gradient equal to the group velocity
    n = np.array([0.5, -0.3, 0.8])
    n /= np.linalg.norm(n)
    _, _, group = ch.velocities(ch.C_2014, n[None])
    for i in range(3):
        d = np.eye(3)[i] * 1e-6

        def omega(k):
            return np.linalg.norm(k) * ch.velocities(ch.C_2014, (k / np.linalg.norm(k))[None])[0][0]

        np.testing.assert_allclose((omega(n + d) - omega(n - d)) / 2e-6, group[0, i], rtol=1e-6)


def test_isotropic_medium():
    lam, mu = 4.0, 2.0
    c = np.zeros((6, 6))
    c[:3, :3] = lam
    c[np.arange(3), np.arange(3)] = lam + 2 * mu
    c[np.arange(3, 6), np.arange(3, 6)] = mu
    for solver in ch.SOLVERS.values():
        phase = ch.velocities(c, NORMALS, solver)[0]
        np.testing.assert_allclose(phase, np.tile(np.sqrt([mu, mu, lam + 2 * mu]), (len(phase), 1)),
                                   rtol=1e-7)
