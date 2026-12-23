"""Far-field amplitudes of a 2D moment-tensor point source.

The moment tensor is the vector ``m = (M11, M22, M12)``. For a receiver in the
unit direction ``n`` at distance ``r`` in a homogeneous isotropic medium

    P, radial:      a = n' M n / (4 pi rho vp**3 sqrt(r))
    S, transverse:  a = t' M n / (4 pi rho vs**3 sqrt(r)),   t = (n2, -n1)

``sqrt(r)`` is the geometric spreading in 2D. This is ``F_ISO_AMG.m`` written in
radial and transverse components.
"""
from dataclasses import dataclass

import numpy as np


@dataclass(frozen=True)
class Medium:
    vp: float = 6000.0      # m/s
    vs: float = 3340.0      # m/s
    rho: float = 2000.0     # kg/m3


def directions(receivers, source=(0.0, 0.0)):
    """Unit vectors to the receivers, unit transverse vectors and distances."""
    d = np.asarray(receivers, float) - np.asarray(source, float)
    r = np.linalg.norm(d, axis=1)
    n = d / r[:, None]
    t = np.column_stack([n[:, 1], -n[:, 0]])
    return n, t, r


def operators(receivers, source=(0.0, 0.0), medium=Medium()):
    """Matrices ``Gp`` and ``Gs`` (receivers x 3) with ``a = G @ m``."""
    n, _, r = directions(receivers, source)
    n1, n2 = n[:, 0], n[:, 1]
    gp = np.column_stack([n1 * n1, n2 * n2, 2 * n1 * n2])
    gs = np.column_stack([n1 * n2, -n1 * n2, n2 * n2 - n1 * n1])
    spread = 4 * np.pi * medium.rho * np.sqrt(r)
    return gp / (spread * medium.vp ** 3)[:, None], gs / (spread * medium.vs ** 3)[:, None]


def circle(radius, angles_deg, centre=(0.0, 0.0)):
    """Receivers on a circle; angles are measured clockwise from the +y axis."""
    a = np.radians(angles_deg)
    return np.asarray(centre, float) + radius * np.column_stack([np.sin(a), np.cos(a)])
