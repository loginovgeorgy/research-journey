"""Waves in a vertically transversely isotropic (VTI) medium.

Exact phase and ray (group) velocities and polarizations from the Christoffel
matrix (``Indicatrice2D.m``) and Thomsen's weak-anisotropy approximation
(``ThomsenApproach.m``). Angles are from the symmetry axis, in the x-z plane.
"""
import numpy as np

VOIGT = np.array([[0, 5, 4], [5, 1, 3], [4, 3, 2]])
WAVES = ('qP', 'qSV', 'SH')


def stiffness(a, c, f, l, n):
    """Voigt matrix from C11, C33, C13, C44, C66."""
    h = a - 2 * n
    m = np.zeros((6, 6))
    m[:3, :3] = [[a, h, f], [h, a, f], [f, f, c]]
    m[3, 3] = m[4, 4] = l
    m[5, 5] = n
    return m


def parameters(m):
    return dict(a=m[0, 0], c=m[2, 2], f=m[0, 2], l=m[3, 3], n=m[5, 5])


def isotropic(vp, vs, rho):
    mu, lam = rho * vs ** 2, rho * (vp ** 2 - 2 * vs ** 2)
    return stiffness(lam + 2 * mu, lam + 2 * mu, lam, mu, mu)


def perturb(m, **percent):
    """Change the named moduli (a, c, f, l, n) by the given percentages."""
    p = parameters(m)
    for name, value in percent.items():
        p[name] *= 1 + value / 100
    return stiffness(**p)


def thomsen(m, rho):
    """vp0, vs0, epsilon, delta, gamma."""
    a, c, f, l, n = parameters(m).values()
    return (np.sqrt(c / rho), np.sqrt(l / rho), (a - c) / (2 * c),
            ((f + l) ** 2 - (c - l) ** 2) / (2 * c * (c - l)), (n - l) / (2 * l))


def exact(m, rho, theta):
    """For every wave: phase velocity, ray vector (x, z) and polarization."""
    theta = np.atleast_1d(theta)
    normal = np.stack([np.sin(theta), np.zeros_like(theta), np.cos(theta)], axis=1)
    tensor = m[VOIGT[:, :, None, None], VOIGT[None, None, :, :]]
    gamma = np.einsum('ijkl,ti,tk->tjl', tensor, normal, normal) / rho
    values, vectors = np.linalg.eigh(gamma)
    rows = np.arange(len(theta))
    sh = np.abs(vectors[:, 1, :]).argmax(axis=1)
    rest = np.array([[k for k in range(3) if k != s] for s in sh])
    order = {'qSV': rest[:, 0], 'qP': rest[:, 1], 'SH': sh}
    result = {}
    for wave in WAVES:
        k = order[wave]
        velocity = np.sqrt(values[rows, k])
        polar = vectors[rows, :, k]
        polar = polar * np.where((polar * normal).sum(axis=1) < -1e-12, -1.0, 1.0)[:, None]
        ray = np.einsum('ijkl,tj,tl,tk->ti', tensor, polar, polar, normal) / (rho * velocity)[:, None]
        result[wave] = (velocity, ray[:, [0, 2]], polar)
    return result


def weak_anisotropy(m, rho, theta):
    """Thomsen's approximation: velocity and ray angle for phase angles ``theta``."""
    vp0, vs0, eps, delta, gamma = thomsen(m, rho)
    sigma = (vp0 / vs0) ** 2 * (eps - delta)
    s, c = np.sin(theta), np.cos(theta)

    def angle(factor):
        return np.arctan2(s * factor, c)

    return {
        'qP': (vp0 * (1 + delta * s ** 2 * c ** 2 + eps * s ** 4),
               angle(1 + 2 * delta + 4 * (eps - delta) * s ** 2)),
        'qSV': (vs0 * (1 + sigma * s ** 2 * c ** 2), angle(1 + 2 * sigma * (1 - 2 * s ** 2))),
        'SH': (vs0 * (1 + gamma * s ** 2), angle(1 + 2 * gamma)),
    }


def triplicates(m, rho, wave):
    """True if some ray direction is reached by more than one branch."""
    ray = exact(m, rho, np.linspace(0, np.pi / 2, 721))[wave][1]
    return bool(np.any(np.diff(np.arctan2(ray[:, 0], ray[:, 1])) < 0))


def ray_velocity(m, rho, wave, angles):
    """Exact ray speed in the ray directions ``angles``; the fastest branch if several."""
    theta = np.linspace(0, np.pi / 2, 1441)
    ray = exact(m, rho, theta)[wave][1]
    direction = np.arctan2(ray[:, 0], ray[:, 1])
    speed = np.linalg.norm(ray, axis=1)
    angles = np.clip(angles, direction.min(), direction.max())
    step = np.diff(direction)
    weight = (np.asarray(angles)[:, None] - direction[:-1]) / np.where(step == 0, 1e-300, step)
    values = speed[:-1] + weight * np.diff(speed)
    return np.where((weight >= -1e-9) & (weight <= 1 + 1e-9), values, -np.inf).max(axis=1)


def effective_velocity(m, rho, wave, depth, offsets):
    """The single isotropic velocity that best fits the times out to each offset."""
    r = np.hypot(offsets, depth)
    t = r / ray_velocity(m, rho, wave, np.arctan2(offsets, depth))
    return np.cumsum(r ** 2) / np.cumsum(t * r)
