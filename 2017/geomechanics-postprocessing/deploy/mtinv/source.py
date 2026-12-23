"""What a 2D moment tensor says about the fracture.

A crack with unit normal ``n`` whose faces move apart in the unit direction
``u`` has ``M ~ lambda (u.n) I + mu (u n' + n u')``. With ``s = u.n`` the
eigenvalues are ``(lambda + mu) s +- mu``: ``s = 1`` is pure opening, ``s = 0``
pure shear.
"""
import numpy as np


def matrix(m):
    return np.array([[m[0], m[2]], [m[2], m[1]]], dtype=float)


def principal(m):
    """Eigenvalues (largest first) and the angle of the first axis from +x, degrees."""
    values, vectors = np.linalg.eigh(matrix(m))
    e1 = vectors[:, 1]
    return values[::-1], float(np.degrees(np.arctan2(e1[1], e1[0])) % 180)


def crack_tensor(normal_deg, opening_deg, vp=6000.0, vs=3340.0):
    """Tensor of a unit crack.

    ``normal_deg`` is the direction of the crack normal from +x; ``opening_deg``
    is the angle between the motion and the crack plane (90 tensile, 0 shear).
    """
    lam_mu = (vp / vs) ** 2 - 2            # lambda / mu
    n_angle = np.radians(normal_deg)
    u_angle = n_angle - np.radians(90 - opening_deg)
    n = np.array([np.cos(n_angle), np.sin(n_angle)])
    u = np.array([np.cos(u_angle), np.sin(u_angle)])
    full = lam_mu * (u @ n) * np.eye(2) + np.outer(u, n) + np.outer(n, u)
    return np.array([full[0, 0], full[1, 1], full[0, 1]])


def interpret(m, vp=6000.0, vs=3340.0):
    """Opening angle and the two crack orientations that explain the tensor.

    A tensor cannot tell the crack plane from the plane normal to the motion, so
    two orientations are returned (they coincide for pure opening).
    """
    (l1, l2), axis = principal(m)
    iso, dev = (l1 + l2) / 2, (l1 - l2) / 2
    mu_over = 1 / ((vp / vs) ** 2 - 1)     # mu / (lambda + mu)
    s = iso / dev * mu_over if dev > 0 else np.sign(iso) * np.inf
    consistent = bool(abs(s) <= 1.05)      # tolerance for noisy estimates
    s = float(np.clip(s, -1, 1))
    half = np.degrees(np.arctan2(np.sqrt(1 - s), np.sqrt(1 + s)))
    normals = [(axis + half) % 180, (axis - half) % 180]
    return {
        'eigenvalues': (float(l1), float(l2)),
        'principal_axis_deg': axis,
        'isotropic_fraction': float(abs(iso) / (abs(iso) + dev)) if abs(iso) + dev else 0.0,
        'opening_deg': float(np.degrees(np.arcsin(s))),
        # directions of the crack planes (normal + 90), from +x
        'crack_planes_deg': [float((a + 90) % 180) for a in normals],
        'single_crack': consistent,
    }
