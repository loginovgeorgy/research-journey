"""Separation of waves on a three-component record by rotation to principal axes.

``C_3CSDataWFSeparation.m``: the eigenvectors of the covariance of the three
components give new axes, and waves with orthogonal polarizations (P and S) end
up on different ones.
"""
import numpy as np


def covariance_axes(u):
    """Columns are the principal axes of the record ``u`` (samples, 3), strongest first."""
    d = u - u.mean(axis=0)
    values, vectors = np.linalg.eigh(d.T @ d / len(d))
    return vectors[:, ::-1]


def rotate(u):
    return u @ covariance_axes(u)


def ricker(t, f):
    a = (np.pi * f * t) ** 2
    return (1 - 2 * a) * np.exp(-a)


def record(noise=0.05, seed=0, dt=0.001):
    """P then a stronger S wave with orthogonal polarizations."""
    t = np.arange(0, 0.6, dt)
    p_axis = np.array([0.55, 0.45, 0.70])
    p_axis /= np.linalg.norm(p_axis)
    s_axis = np.cross(p_axis, [0.0, 0.0, 1.0])
    s_axis /= np.linalg.norm(s_axis)
    p = np.outer(0.5 * ricker(t - 0.15, 40), p_axis)
    s = np.outer(1.0 * ricker(t - 0.35, 25), s_axis)
    u = p + s + noise * np.random.default_rng(seed).standard_normal((len(t), 3))
    return t, u, p, s


def purity(wave):
    """Share of the energy of a single wave on its strongest component."""
    energy = (wave ** 2).sum(axis=0)
    return float(energy.max() / energy.sum())
