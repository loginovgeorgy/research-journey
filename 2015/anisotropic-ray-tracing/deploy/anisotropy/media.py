"""Transversely isotropic layers: stiffness, phase and ray velocities.

The travel time of a straight segment ``r`` in a homogeneous anisotropic medium
is the largest ``p . r`` over the slowness surface, and its gradient by ``r`` is
the slowness vector ``p`` where the maximum is reached. This is all the ray
tracer needs; for a shear wave with a triplication the maximum is the first
arrival.
"""
from dataclasses import dataclass, field

import numpy as np

VOIGT = np.array([[0, 5, 4], [5, 1, 3], [4, 3, 2]])
WAVES = ('qP', 'qSV', 'SH')


def thomsen_stiffness(vp0, vs0, epsilon, delta, gamma):
    """Density-normalised 6x6 stiffness of a medium with a vertical symmetry axis."""
    c33, c44 = vp0 ** 2, vs0 ** 2
    c11 = c33 * (1 + 2 * epsilon)
    c66 = c44 * (1 + 2 * gamma)
    c13 = np.sqrt((c33 - c44) * (c33 * (1 + 2 * delta) - c44)) - c44
    c = np.zeros((6, 6))
    c[0, 0] = c[1, 1] = c11
    c[2, 2] = c33
    c[3, 3] = c[4, 4] = c44
    c[5, 5] = c66
    c[0, 1] = c[1, 0] = c11 - 2 * c66
    c[0, 2] = c[2, 0] = c[1, 2] = c[2, 1] = c13
    return c


def rotation(tilt, azimuth):
    """Turns the vertical axis by ``tilt`` towards ``azimuth`` (radians)."""
    ct, st, ca, sa = np.cos(tilt), np.sin(tilt), np.cos(azimuth), np.sin(azimuth)
    return np.array([[ca, -sa, 0], [sa, ca, 0], [0, 0, 1]]) @ \
        np.array([[ct, 0, st], [0, 1, 0], [-st, 0, ct]]) @ \
        np.array([[ca, sa, 0], [-sa, ca, 0], [0, 0, 1]])


def _fibonacci(n):
    z = 1 - 2 * (np.arange(n) + 0.5) / n
    phi = np.pi * (1 + 5 ** 0.5) * np.arange(n)
    r = np.sqrt(1 - z * z)
    return np.stack([r * np.cos(phi), r * np.sin(phi), z], axis=1)


@dataclass
class TransverselyIsotropic:
    """One wave in a tilted transversely isotropic layer (Thomsen parameters)."""
    vp0: float
    vs0: float
    epsilon: float = 0.0
    delta: float = 0.0
    gamma: float = 0.0
    wave: str = 'qP'
    tilt: float = 0.0
    azimuth: float = 0.0
    grid: int = 4000
    _tensor: np.ndarray = field(init=False, repr=False)

    def __post_init__(self):
        if self.wave not in WAVES:
            raise ValueError(f'wave must be one of {WAVES}')
        c = thomsen_stiffness(self.vp0, self.vs0, self.epsilon, self.delta, self.gamma)
        self._tensor = c[VOIGT[:, :, None, None], VOIGT[None, None, :, :]]
        self._rotation = rotation(self.tilt, self.azimuth)
        self._normals = _fibonacci(self.grid)
        self._slowness = self._normals / self._velocity(self._normals)[:, None]

    def _velocity(self, normals):
        """Phase velocity for unit normals in the symmetry frame, shape (n,)."""
        if self.wave == 'SH':
            sin2 = 1 - normals[:, 2] ** 2
            return self.vs0 * np.sqrt(1 + 2 * self.gamma * sin2)
        # qP and qSV from the Christoffel matrix in the vertical plane of the normal
        s2 = 1 - normals[:, 2] ** 2
        c2 = normals[:, 2] ** 2
        t = self._tensor
        c11, c33, c13, c44 = t[0, 0, 0, 0], t[2, 2, 2, 2], t[0, 0, 2, 2], t[0, 2, 0, 2]
        a = c11 * s2 + c44 * c2
        b = c44 * s2 + c33 * c2
        off = (c13 + c44) ** 2 * s2 * c2
        root = np.sqrt((a - b) ** 2 + 4 * off)
        return np.sqrt((a + b + (root if self.wave == 'qP' else -root)) / 2)

    def phase_velocity(self, normals):
        return self._velocity(np.atleast_2d(normals) @ self._rotation)

    def time_and_slowness(self, segments):
        """Times of straight segments (n, 3) and the slowness vector of each."""
        local = np.atleast_2d(segments) @ self._rotation
        times = np.empty(len(local))
        slowness = np.empty_like(local)
        for k, r in enumerate(local):
            values = self._slowness @ r
            n = self._normals[values.argmax()]
            step = 0.03
            # Newton iterations in the tangent plane of the sphere
            for _ in range(20):
                u = np.cross(n, [1.0, 0, 0] if abs(n[0]) < 0.9 else [0, 1.0, 0])
                u /= np.linalg.norm(u)
                w = np.cross(n, u)
                h = min(step, 1e-4)
                offsets = np.array([[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [1, 1]]) * h
                m = n + offsets @ np.array([u, w])
                m /= np.linalg.norm(m, axis=1)[:, None]
                f = (m @ r) / self._velocity(m)
                g = np.array([f[1] - f[2], f[3] - f[4]]) / (2 * h)
                hxx = (f[1] - 2 * f[0] + f[2]) / h ** 2
                hyy = (f[3] - 2 * f[0] + f[4]) / h ** 2
                hxy = (f[5] - f[1] - f[3] + f[0]) / h ** 2
                hessian = np.array([[hxx, hxy], [hxy, hyy]])
                if np.all(np.linalg.eigvalsh(hessian) < 0):
                    move = -np.linalg.solve(hessian, g)
                else:
                    move = g / (np.linalg.norm(g) + 1e-30) * step
                length = np.linalg.norm(move)
                if length > step:
                    move *= step / length
                trial = n + move @ np.array([u, w])
                trial /= np.linalg.norm(trial)
                if (trial @ r) / self._velocity(trial[None])[0] >= f[0]:
                    n = trial
                else:
                    step /= 4
                if np.linalg.norm(move) < 1e-9 or step < 1e-8:
                    break
            v = self._velocity(n[None])[0]
            times[k] = (n @ r) / v
            slowness[k] = n / v
        return times, slowness @ self._rotation.T
