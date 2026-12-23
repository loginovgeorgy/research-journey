"""Moment-tensor inversion from picked P and S amplitudes."""
from dataclasses import dataclass

import numpy as np
from scipy.optimize import least_squares

from .operator import Medium, operators


@dataclass
class Solution:
    m: np.ndarray           # (M11, M22, M12)
    std: np.ndarray         # standard errors from the residuals
    condition: float        # condition number of the system
    misfit: float           # norm of the residual / norm of the data
    vs: float | None = None


def _system(receivers, ap, as_, source, medium):
    gp, gs = operators(receivers, source, medium)
    blocks = [(g, np.asarray(a, float)) for g, a in ((gp, ap), (gs, as_)) if a is not None]
    g = np.vstack([b[0] for b in blocks])
    d = np.concatenate([b[1] for b in blocks])
    keep = np.isfinite(d)
    return g[keep], d[keep]


def _solution(g, d, m, residual, vs=None):
    dof = max(len(d) - len(m), 1)
    scale = np.abs(g).max()
    gn = g / scale
    cov = np.linalg.pinv(gn.T @ gn) * (residual @ residual) / dof
    return Solution(m=m, std=np.sqrt(np.diag(cov)) / scale, condition=float(np.linalg.cond(gn)),
                    misfit=float(np.linalg.norm(residual) / np.linalg.norm(d)), vs=vs)


def invert(receivers, ap=None, as_=None, source=(0.0, 0.0), medium=Medium(), damping=0.0):
    """Linear least squares for signed amplitudes. Either wave type may be omitted.

    ``damping`` is a Tikhonov weight relative to the largest singular value.
    S amplitudes alone do not see the isotropic part of the tensor.
    """
    g, d = _system(receivers, ap, as_, source, medium)
    scale = np.abs(g).max()
    gn = g / scale
    if damping:
        weight = damping * np.linalg.norm(gn, 2)
        m = np.linalg.lstsq(np.vstack([gn, weight * np.eye(3)]),
                            np.concatenate([d, np.zeros(3)]), rcond=None)[0] / scale
    else:
        m = np.linalg.lstsq(gn, d, rcond=None)[0] / scale
    return _solution(g, d, m, g @ m - d)


def invert_magnitudes(receivers, ap, as_, source=(0.0, 0.0), medium=Medium(), starts=20, seed=0):
    """Fit ``|a| = |G m|`` when the polarities are unknown.

    ``m`` and ``-m`` are indistinguishable; the solution with a non-negative
    trace (opening rather than closing) is returned.
    """
    g, d = _system(receivers, np.abs(ap), np.abs(as_), source, medium)
    scale = np.abs(g).max()
    gn, size = g / scale, np.linalg.norm(d)
    rng = np.random.default_rng(seed)
    guess = size / np.sqrt(len(d))
    fits = [least_squares(lambda x: (np.abs(gn @ x) - d) / size, rng.standard_normal(3) * guess,
                          x_scale=guess) for _ in range(starts)]
    m = min(fits, key=lambda f: f.cost).x / scale
    if m[0] + m[1] < 0:
        m = -m
    return _solution(g, d, m, np.abs(g @ m) - d)


def invert_with_vs(receivers, ap, as_, source=(0.0, 0.0), medium=Medium()):
    """Estimate the S velocity together with the tensor (``vp`` stays fixed).

    P amplitudes fix the tensor and S amplitudes then fix ``vs``, so both wave
    types are needed and the source must not be purely isotropic.
    """
    first = invert(receivers, ap=ap, source=source, medium=medium)
    gp, gs = operators(receivers, source, medium)
    scale = np.abs(gp).max()
    d = np.concatenate([ap, as_])
    size = np.linalg.norm(d)

    def residual(x):
        model = np.concatenate([gp @ x[:3], gs @ x[:3] / x[3] ** 3]) / scale
        return (model - d) / size

    fit = least_squares(residual, np.append(first.m * scale, 1.0), x_scale='jac')
    m, ratio = fit.x[:3] / scale, fit.x[3]
    g = np.vstack([gp, gs / ratio ** 3])
    return _solution(g, d, m, g @ m - d, vs=float(medium.vs * ratio))
