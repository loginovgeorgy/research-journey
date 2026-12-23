"""Two-point ray tracing through layers with plane interfaces, by bending.

The unknowns are the points where the ray crosses the interfaces; Fermat's
principle says the travel time is stationary in them (``F_RT_ISO_3D`` of the
MATLAB code). A layer is any object with ``time_and_slowness(segments)``, so the
same routine serves anisotropic layers.
"""
from dataclasses import dataclass

import numpy as np
from scipy.optimize import minimize


@dataclass
class Isotropic:
    velocity: float

    def time_and_slowness(self, segments):
        """Times of straight segments (n, 3) and their gradients by the segment."""
        length = np.linalg.norm(segments, axis=1)
        safe = np.maximum(length, 1e-12)
        return length / self.velocity, segments / (safe[:, None] * self.velocity)


@dataclass
class Plane:
    """Interface ``z = depth + dip_x * x + dip_y * y`` (z points down)."""
    depth: float
    dip_x: float = 0.0
    dip_y: float = 0.0

    def z(self, x, y):
        return self.depth + self.dip_x * x + self.dip_y * y


@dataclass
class Ray:
    time: float
    points: np.ndarray          # source, crossing points, receiver
    layers: list                # layer index of every segment
    slowness: np.ndarray        # slowness vector of every segment


def layer_of(point, interfaces):
    """Index of the layer that holds the point (0 above the first interface)."""
    return sum(point[2] > p.z(point[0], point[1]) for p in interfaces)


def trace(source, receiver, interfaces, layers, tolerance=1e-10):
    """First transmitted ray from source to receiver.

    ``interfaces`` are ordered from the top, ``layers`` has one entry more.
    Reflections and head waves are not considered.
    """
    source, receiver = np.asarray(source, float), np.asarray(receiver, float)
    a, b = layer_of(source, interfaces), layer_of(receiver, interfaces)
    step = 1 if b >= a else -1
    path = list(range(a, b + step, step))
    crossed = [interfaces[min(i, i + step)] for i in path[:-1]]

    def points(flat):
        xy = flat.reshape(-1, 2)
        mid = [(x, y, plane.z(x, y)) for (x, y), plane in zip(xy, crossed)]
        return np.array([source, *mid, receiver])

    def slowness_of(pts):
        segments = np.diff(pts, axis=0)
        times, slowness = np.empty(len(path)), np.empty((len(path), 3))
        for k, layer in enumerate(path):
            t, p = layers[layer].time_and_slowness(segments[k:k + 1])
            times[k], slowness[k] = t[0], p[0]
        return times, slowness

    scale = max(np.linalg.norm(receiver - source), 1.0)

    def objective(flat):
        times, slowness = slowness_of(points(flat * scale))
        # a crossing point ends one segment and starts the next one
        jump = slowness[:-1] - slowness[1:]
        dips = np.array([[1, 0, p.dip_x, 0, 1, p.dip_y] for p in crossed]).reshape(-1, 2, 3)
        gradient = np.einsum('nij,nj->ni', dips, jump)
        return times.sum() * 1000, gradient.ravel() * scale * 1000      # ms

    if crossed:
        along = np.linspace(0, 1, len(path) + 1)[1:-1]
        start = (source[:2] + along[:, None] * (receiver - source)[:2]).ravel() / scale
        solution = minimize(objective, start, jac=True, method='BFGS',
                            options={'gtol': tolerance})
        pts = points(solution.x * scale)
    else:
        pts = np.array([source, receiver])
    times, slowness = slowness_of(pts)
    return Ray(float(times.sum()), pts, path, slowness)
