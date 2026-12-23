"""Source location from P and S times (``F_INV_3D_ISO``), with the origin time."""
import numpy as np
from scipy.optimize import least_squares

from .bending import trace


def times_and_gradients(source, receivers, interfaces, models):
    """Times and their derivatives by the source position.

    ``models`` maps a wave name to its list of layers. The derivative of the
    time by the source is minus the slowness vector at the source.
    """
    times, gradients = [], []
    for layers in models.values():
        for receiver in receivers:
            ray = trace(source, receiver, interfaces, layers)
            times.append(ray.time)
            gradients.append(-ray.slowness[0])
    return np.array(times), np.array(gradients)


def locate(observed, receivers, interfaces, models, start, sigma=0.001):
    """Fit source position and origin time.

    ``observed`` are times ordered wave by wave, receiver by receiver. Returns
    ``(position, origin_time, rms_residual)``.
    """
    cache = {}

    def solve(m):
        key = m[:3].tobytes()
        if key not in cache:
            cache.clear()
            cache[key] = times_and_gradients(m[:3], receivers, interfaces, models)
        return cache[key]

    def residual(m):
        return (solve(m)[0] + m[3] - observed) / sigma

    def jacobian(m):
        g = solve(m)[1]
        return np.hstack([g, np.ones((len(g), 1))]) / sigma

    first = np.append(start, observed.min() - 0.1)
    result = least_squares(residual, first, jac=jacobian, x_scale=[100, 100, 100, 0.02])
    return result.x[:3], float(result.x[3]), float(np.sqrt(np.mean((result.fun * sigma) ** 2)))
