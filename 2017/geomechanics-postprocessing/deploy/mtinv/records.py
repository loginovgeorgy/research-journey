"""Waveforms: synthetic records, the simulator's text output and amplitude picking."""
from pathlib import Path

import numpy as np

from .operator import Medium, directions, operators


def ricker(t, t0, freq):
    a = (np.pi * freq * (t - t0)) ** 2
    return (1 - 2 * a) * np.exp(-a)


def synthetic(m, receivers, source=(0.0, 0.0), medium=Medium(), freq=200.0, dt=1e-4,
              t_max=0.09, noise=0.0, rng=None):
    """Far-field displacement ``t, ux, uy`` (time x receivers) of a point source.

    A simplified stand-in for the finite-difference wavefields: one Ricker pulse
    per wave type, no near field and no fracture walls.
    """
    n, tr, r = directions(receivers, source)
    gp, gs = operators(receivers, source, medium)
    t = np.arange(0, t_max, dt)[:, None]
    p = (gp @ m) * ricker(t, r / medium.vp + 1 / freq, freq)
    s = (gs @ m) * ricker(t, r / medium.vs + 1 / freq, freq)
    ux = p * n[:, 0] + s * tr[:, 0]
    uy = p * n[:, 1] + s * tr[:, 1]
    if noise:
        rng = rng or np.random.default_rng(0)
        sigma = noise * max(np.abs(ux).max(), np.abs(uy).max())
        ux = ux + sigma * rng.standard_normal(ux.shape)
        uy = uy + sigma * rng.standard_normal(uy.shape)
    return t[:, 0], ux, uy


def rotate(ux, uy, receivers, source=(0.0, 0.0)):
    """Radial and transverse components."""
    n, tr, _ = directions(receivers, source)
    return ux * n[:, 0] + uy * n[:, 1], ux * tr[:, 0] + uy * tr[:, 1]


def detrend(a):
    """Remove the straight line through the first and last samples (``Cdetrend.m``)."""
    w = np.linspace(0, 1, len(a))[:, None]
    return a - (a[:1] * (1 - w) + a[-1:] * w)


def pick(t, ur, ut, receivers, source=(0.0, 0.0), medium=Medium(), freq=200.0, window=None,
         method='common'):
    """Signed P amplitudes on the radial and S amplitudes on the transverse component.

    Both methods search a window around the straight-ray arrival time.

    ``'peak'``   the largest absolute value of each trace, as ``get_max_amplitude.m``.
                 With noise it picks the noise peaks too and overestimates amplitudes.
    ``'common'`` one delay after the arrival time for the whole array (the one with
                 most energy), then the value of every trace at that moment.
    """
    if method not in ('common', 'peak'):
        raise ValueError(f'unknown method {method!r}')
    _, _, r = directions(receivers, source)
    half = window if window is not None else 0.8 / freq
    step = t[1] - t[0]
    lags = np.arange(-half, half + step / 2, step)
    out = []
    for data, velocity in ((ur, medium.vp), (ut, medium.vs)):
        centre = r / velocity + 1 / freq
        if method == 'peak':
            masked = np.where(np.abs(t[:, None] - centre) <= half, data, 0.0)
            index = np.abs(masked).argmax(axis=0)
            out.append(masked[index, np.arange(masked.shape[1])])
        else:
            shifted = np.array([np.interp(c + lags, t, trace) for c, trace in zip(centre, data.T)])
            out.append(shifted[:, (shifted ** 2).sum(axis=0).argmax()])
    return out[0], out[1]


def read_simulation(folder, n):
    """Read ``UX_n.dat``, ``Uy_n.dat`` (time, then one column per receiver) and
    ``XY_n.dat`` (receiver x, y in the first two columns), as ``dat2mat.m`` did.

    Returns ``t, ux, uy, receivers``.
    """
    folder = Path(folder)
    x = np.loadtxt(folder / f'UX_{n}.dat', ndmin=2)
    y = np.loadtxt(folder / f'Uy_{n}.dat', ndmin=2)
    receivers = np.loadtxt(folder / f'XY_{n}.dat', ndmin=2)[:, :2]
    steps = min(len(x), len(y))
    t, ux, uy = x[:steps, 0] - x[0, 0], x[:steps, 1:], y[:steps, 1:]
    if not ux.shape[1] == uy.shape[1] == len(receivers):
        raise ValueError(f'{ux.shape[1]} traces, {len(receivers)} receivers')
    return t, ux, uy, receivers
