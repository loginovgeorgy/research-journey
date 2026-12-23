"""Trace and image preparation (``src/utils/process.py``)."""
import numpy as np
from scipy.ndimage import uniform_filter1d


def trapezoid(ns, dt, corners):
    """Amplitude response of a trapezoidal band-pass on the rfft frequencies.

    ``corners`` are four frequencies in Hz: zero, full, full, zero.
    """
    f1, f2, f3, f4 = corners
    freq = np.fft.rfftfreq(ns, dt)
    return np.interp(freq, [f1, f2, f3, f4], [0.0, 1.0, 1.0, 0.0], left=0.0, right=0.0)


def band_pass(x, dt, corners, axis=-1):
    """Zero-phase band-pass by multiplying the spectrum with a trapezoid."""
    ns = x.shape[axis]
    response = trapezoid(ns, dt, corners)
    shape = [1] * x.ndim
    shape[axis] = -1
    return np.fft.irfft(np.fft.rfft(x, axis=axis) * response.reshape(shape), ns, axis=axis)


def normalise(x, axis=-1, mode='peak', eps=1e-16):
    """Remove the mean; scale by the peak amplitude or by the standard deviation."""
    x = x - x.mean(axis=axis, keepdims=True)
    scale = {'peak': lambda: np.abs(x).max(axis=axis, keepdims=True),
             'std': lambda: x.std(axis=axis, keepdims=True)}[mode]()
    return x / (scale + eps)


def rms_agc(traces, window=301, target=1.0, axis=-1, eps=1e-16):
    """Automatic gain control: divide by the running RMS about the running mean."""
    mean = uniform_filter1d(traces, window, axis=axis, mode='nearest')
    power = uniform_filter1d(traces ** 2, window, axis=axis, mode='nearest')
    rms = np.sqrt(np.maximum(power - mean ** 2, 0))
    return traces * target / (rms + eps)


def image_sample(cube, mask, location, size=64, axis=0):
    """A ``size`` x ``size`` patch of a section of ``cube`` and of ``mask``.

    The section is taken at ``location[axis]`` across ``axis``; the patch is
    centred at the two other coordinates and shifted to stay inside the section.
    """
    if size % 2:
        raise ValueError(f'size should be even, got {size}')
    section = cube.take(location[axis], axis=axis)
    labels = mask.take(location[axis], axis=axis)
    centre = [c for i, c in enumerate(location) if i != axis]
    window = []
    for c, n in zip(centre, section.shape):
        if n < size:
            raise ValueError(f'section {section.shape} is smaller than the patch')
        start = int(np.clip(c - size // 2, 0, n - size))
        window.append(slice(start, start + size))
    return section[tuple(window)], labels[tuple(window)]
