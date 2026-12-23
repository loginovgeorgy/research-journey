"""Layer parameters from travel times of a walkaway survey (``M_Inversion``).

By Fermat's principle the derivative of a time by a layer parameter can be taken
with the ray path held fixed, so each iteration traces every ray only once.
"""
import numpy as np
from scipy.optimize import least_squares

from raytrace.bending import trace

from .media import TransverselyIsotropic

# Thomsen parameters each wave depends on (vs0 hardly affects qP, so it is left out there)
FREE = {'qP': ('vp0', 'epsilon', 'delta'), 'SH': ('vs0', 'gamma')}
BOUNDS = {'vp0': (1500, 6000), 'vs0': (700, 3500), 'epsilon': (-0.15, 0.6),
          'delta': (-0.2, 0.5), 'gamma': (-0.15, 0.6)}
SCALE = {'vp0': 200, 'vs0': 100, 'epsilon': 0.1, 'delta': 0.1, 'gamma': 0.1}


def medium(wave, params, base):
    return TransverselyIsotropic(**{**base, **params}, wave=wave, grid=1500)


def times(pairs, interfaces, layers):
    return np.array([trace(s, r, interfaces, layers, tolerance=1e-7).time for s, r in pairs])


def invert(observed, pairs, interfaces, wave, start, names=None, sigma=0.0005, max_iterations=15):
    """Fit the layers to the times of one wave.

    ``start`` is a list of dicts of Thomsen parameters, one per layer; ``names``
    are the parameters to adjust (all others stay fixed). Returns the fitted
    dicts and the RMS residual in seconds.
    """
    names = names or FREE[wave]
    n_layers = len(start)

    def unpack(m):
        return [{**start[k], **dict(zip(names, m[k * len(names):(k + 1) * len(names)]))}
                for k in range(n_layers)]

    cache = {}

    def rays(m):
        key = m.tobytes()
        if key not in cache:
            cache.clear()
            layers = [medium(wave, p, p) for p in unpack(m)]
            cache[key] = [trace(s, r, interfaces, layers, tolerance=1e-7) for s, r in pairs]
        return cache[key]

    def residual(m):
        return (np.array([ray.time for ray in rays(m)]) - observed) / sigma

    def jacobian(m):
        traced = rays(m)
        j = np.zeros((len(pairs), len(m)))
        for k, params in enumerate(unpack(m)):
            segments, owner = [], []
            for row, ray in enumerate(traced):
                for i, layer in enumerate(ray.layers):
                    if layer == k:
                        segments.append(ray.points[i + 1] - ray.points[i])
                        owner.append(row)
            if not segments:
                continue
            segments, owner = np.array(segments), np.array(owner)
            base = medium(wave, params, params).time_and_slowness(segments)[0]
            for c, name in enumerate(names):
                h = 1e-4 * SCALE[name]
                changed = {**params, name: params[name] + h}
                moved = medium(wave, changed, changed).time_and_slowness(segments)[0]
                np.add.at(j[:, k * len(names) + c], owner, (moved - base) / h)
        return j / sigma

    first = np.array([start[k][n] for k in range(n_layers) for n in names], float)
    low = np.array([BOUNDS[n][0] for _ in range(n_layers) for n in names], float)
    high = np.array([BOUNDS[n][1] for _ in range(n_layers) for n in names], float)
    scale = np.array([SCALE[n] for _ in range(n_layers) for n in names], float)
    fit = least_squares(residual, first, jac=jacobian, bounds=(low, high), x_scale=scale,
                        max_nfev=max_iterations, ftol=1e-6, xtol=1e-8)
    return unpack(fit.x), float(np.sqrt(np.mean((fit.fun * sigma) ** 2)))
