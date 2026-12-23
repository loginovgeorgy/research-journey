"""Emission tomography: stack surface records over a grid of trial sources.

The C++ summation kernel of 2018 (``getProminenceCPP``) in NumPy, with the
weighting by source mechanism of ``get_weight.m`` / ``vvp_amplitudes.m``:
vertical-component P amplitude ``(n_z / R) * n' M n``.
"""
import numpy as np


def surface_array(arms=8, per_arm=24, first=150.0, last=1500.0):
    """A star of lines around the wellhead: (n, 3) with z = 0."""
    angle = np.linspace(0, 2 * np.pi, arms, endpoint=False)
    radius = np.linspace(first, last, per_arm)
    x, y = np.outer(np.cos(angle), radius).ravel(), np.outer(np.sin(angle), radius).ravel()
    return np.stack([x, y, np.zeros_like(x)], axis=1)


def travel_times(sources, receivers, velocity=2800.0):
    """Straight-ray times (sources, receivers)."""
    return np.linalg.norm(receivers[None, :, :] - sources[:, None, :], axis=2) / velocity


def double_couple(strike, dip, rake):
    """Moment tensor in (x, y, z down) coordinates; angles in degrees."""
    s, d, r = np.radians([strike, dip, rake])
    normal = np.array([-np.sin(d) * np.sin(s), np.sin(d) * np.cos(s), -np.cos(d)])
    slip = np.array([np.cos(r) * np.cos(s) + np.cos(d) * np.sin(r) * np.sin(s),
                     np.cos(r) * np.sin(s) - np.cos(d) * np.sin(r) * np.cos(s),
                     -np.sin(r) * np.sin(d)])
    return np.outer(normal, slip) + np.outer(slip, normal)


def radiation(sources, receivers, moment):
    """Vertical P amplitude at every receiver for every source (sources, receivers)."""
    n = receivers[None, :, :] - sources[:, None, :]
    distance = np.linalg.norm(n, axis=2)
    n = n / distance[..., None]
    return n[..., 2] / distance * np.einsum('sri,ij,srj->sr', n, moment, n)


def ricker(t, f):
    a = (np.pi * f * t) ** 2
    return (1 - 2 * a) * np.exp(-a)


def record(source, moment, receivers, dt=0.002, duration=1.2, origin=0.2, noise=0.0,
           statics=None, freq=25.0, seed=0):
    """Records (receivers, samples); noise is relative to the largest amplitude."""
    t = np.arange(int(round(duration / dt))) * dt
    times = travel_times(source[None], receivers)[0] + origin
    if statics is not None:
        times = times + statics
    amplitude = radiation(source[None], receivers, moment)[0]
    amplitude = amplitude / np.abs(amplitude).max()
    u = amplitude[:, None] * ricker(t[None, :] - times[:, None], freq)
    return u + noise * np.random.default_rng(seed).standard_normal(u.shape)


def align(u, times, dt):
    """Records shifted back by the travel times of every trial source.

    Returns (sources, receivers, samples); ``times`` is (sources, receivers).
    """
    n_receivers, n = u.shape
    shift = np.rint((times - times.min(axis=1, keepdims=True)) / dt).astype(int)
    padded = np.concatenate([u, np.zeros((n_receivers, shift.max() + 1))], axis=1)
    return padded[np.arange(n_receivers)[None, :, None], shift[:, :, None] + np.arange(n)]


def stack(u, times, dt, weights=None, mode='amplitude', window=0.04, chunk=128):
    """Stack along the travel times of every trial source.

    ``weights`` (sources, receivers) are, for example, the signs of a radiation
    pattern. Returns (sources, origin samples):

    * ``amplitude`` - weighted sum, divided by the number of receivers;
    * ``energy`` - mean of squares (no sign assumption);
    * ``semblance`` - coherent over total energy in a sliding window.
    """
    out = np.empty((len(times), u.shape[1]))
    kernel = np.ones(max(1, int(round(window / dt))))
    for start in range(0, len(times), chunk):
        moved = align(u, times[start:start + chunk], dt)
        here = slice(start, start + len(moved))
        if weights is not None:
            moved = moved * weights[here, :, None]
        if mode == 'energy':
            out[here] = (moved ** 2).mean(axis=1)
        elif mode == 'amplitude':
            out[here] = moved.mean(axis=1)
        else:
            total = moved.mean(axis=1)
            power = (moved ** 2).mean(axis=1)
            for k in range(len(moved)):
                top = np.convolve(total[k] ** 2, kernel, mode='same')
                bottom = np.convolve(power[k], kernel, mode='same')
                out[start + k] = top / np.maximum(bottom, 1e-12)
    return out


def mechanism_search(u, sources, receivers, dt, mechanism_list):
    """Largest sign-weighted stack over all trial mechanisms for every node.

    For one node the records are aligned once; all mechanisms are then a single
    matrix product. Returns (values, mechanism index) per node.
    """
    times = travel_times(sources, receivers)
    patterns = np.array([np.sign(radiation(sources, receivers, double_couple(*angles)))
                         for angles in mechanism_list])          # (mechanisms, sources, receivers)
    values = np.empty(len(sources))
    which = np.empty(len(sources), int)
    for k in range(len(sources)):
        stacks = patterns[:, k] @ align(u, times[k:k + 1], dt)[0] / len(receivers)
        peak = np.abs(stacks).max(axis=1)
        which[k] = int(peak.argmax())
        values[k] = peak[which[k]]
    return values, which


def grid(x, y, z):
    gx, gy, gz = np.meshgrid(x, y, z, indexing='ij')
    return np.stack([gx.ravel(), gy.ravel(), gz.ravel()], axis=1)


def mechanisms(step=30):
    """Double couples on a coarse grid of strike, dip and rake."""
    return [(s, d, r) for s in range(0, 360, step) for d in range(step, 91, step)
            for r in range(-180, 180, step)]


def locate(u, sources, receivers, dt, method, mechanism_list=None):
    """The image over the trial sources and, for the mechanism search, the angles."""
    if method == 'mechanism search':
        image, which = mechanism_search(u, sources, receivers, dt, mechanism_list)
        return image, mechanism_list[which[image.argmax()]]
    image = np.abs(stack(u, travel_times(sources, receivers), dt, mode=method)).max(axis=1)
    return image, None
