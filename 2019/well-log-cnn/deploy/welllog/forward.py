"""Lateral-sounding signals in a horizontally layered medium.

Point current source on the well axis, isotropic layers, no borehole. The field
is found per radial wavenumber by propagating admittances through the layers
(exact for this medium) and integrating over the wavenumbers.
"""
import numpy as np

# name: (A, M, N) depths relative to the recording point O (middle of MN), m
def _sonde(am, mn, inverted=False):
    a, m, n = 0.0, am, am + mn
    o = (m + n) / 2
    points = np.array([a, m, n]) - o
    return -points if inverted else points


SONDES = {'A0.4M0.1N': _sonde(0.4, 0.1), 'A1.0M0.1N': _sonde(1.0, 0.1),
          'A2.0M0.5N': _sonde(2.0, 0.5), 'A4.0M0.5N': _sonde(4.0, 0.5),
          'N0.5M2.0A': _sonde(2.0, 0.5, inverted=True)}

K = np.logspace(-4, np.log10(150), 180)


def _propagate(admittance, sigma, h):
    """Admittance and log of the field ratio after a layer of thickness ``h``."""
    lam = sigma * K
    r = admittance / lam
    decay = np.exp(-2 * K * h)
    grow, fall = (1 + r), (1 - r) * decay
    return lam * (grow - fall) / (grow + fall), K * h + np.log((grow + fall) / 2)


def potentials(boundaries, resistivity, sources, receivers):
    """Potential at ``receivers[i]`` from a unit current at ``sources[i]``.

    ``boundaries`` are increasing depths, ``resistivity`` has one value more.
    Source and receiver of a pair must not coincide.
    """
    boundaries = np.asarray(boundaries, float)
    sigma = 1.0 / np.asarray(resistivity, float)
    sources, receivers = np.asarray(sources, float), np.asarray(receivers, float)
    nodes = np.unique(np.concatenate([boundaries, sources, receivers]))
    middle = (nodes[:-1] + nodes[1:]) / 2
    between = sigma[np.searchsorted(boundaries, middle)]
    h = np.diff(nodes)

    n = len(nodes)
    down = np.empty((n, len(K)))        # admittance of the solution that decays upwards
    up = np.empty((n, len(K)))          # ... and of the one that decays downwards
    log_down = np.zeros((n, len(K)))
    log_up = np.zeros((n, len(K)))
    down[0] = sigma[np.searchsorted(boundaries, nodes[0], side='left')] * K
    up[-1] = sigma[np.searchsorted(boundaries, nodes[-1], side='right')] * K
    for i in range(n - 1):
        down[i + 1], step = _propagate(down[i], between[i], h[i])
        log_down[i + 1] = log_down[i] + step
    for i in range(n - 2, -1, -1):
        up[i], step = _propagate(up[i + 1], between[i], h[i])
        log_up[i] = log_up[i + 1] + step

    s = np.searchsorted(nodes, sources)
    r = np.searchsorted(nodes, receivers)
    at_source = 1 / (2 * np.pi * (down[s] + up[s]))
    below = (receivers > sources)[:, None]
    ratio = np.where(below, log_up[r] - log_up[s], log_down[r] - log_down[s])
    total = at_source * np.exp(ratio)

    # the homogeneous part with the conductivity at the source is known exactly;
    # only the remainder is integrated numerically
    d = np.abs(receivers - sources)
    sigma_s = (sigma[np.searchsorted(boundaries, sources, side='left')]
               + sigma[np.searchsorted(boundaries, sources, side='right')]) / 2
    homogeneous = np.exp(-K * d[:, None]) / (4 * np.pi * sigma_s[:, None] * K)
    remainder = (total - homogeneous) * K * K          # k dk = k^2 d(ln k)
    weights = np.gradient(np.log(K))
    weights[[0, -1]] /= 2
    head = (total - homogeneous)[:, 0] * K[0] ** 2 / 2     # the piece below the first k
    return 1 / (4 * np.pi * sigma_s * d) + remainder @ weights + head


def apparent_resistivity(boundaries, resistivity, depths, sonde):
    """Curve of one sonde (name from ``SONDES``) at the recording depths."""
    a, m, n = SONDES[sonde]
    depths = np.asarray(depths, float)
    src = np.concatenate([depths + a, depths + a])
    rec = np.concatenate([depths + m, depths + n])
    v = potentials(boundaries, resistivity, src, rec)
    vm, vn = v[:len(depths)], v[len(depths):]
    am, an, mn = abs(m - a), abs(n - a), abs(n - m)
    factor = 4 * np.pi * am * an / mn
    return factor * np.abs(vm - vn)
