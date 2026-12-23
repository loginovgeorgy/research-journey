"""Structure-tensor estimate of the arrival direction on a small patch of receivers.

Loginov, Duchkov and Andersson, EAGE 2016: instead of scanning all slopes, take
the direction of the data gradient, and stack the patch along it. Data are
``u[ix, iy, it]`` on a regular patch.
"""
import numpy as np
from scipy.ndimage import uniform_filter1d
from scipy.signal import butter, sosfiltfilt


def bandpass(u, dt, low=10.0, high=60.0):
    sos = butter(4, [low, high], btype='bandpass', fs=1 / dt, output='sos')
    return sosfiltfilt(sos, u, axis=-1)


def structure_tensor(u, spacing, dt, window=0.04, average='gradient', velocity=2500.0):
    """3x3 tensor for every time sample, shape (nt, 3, 3).

    The components are the derivatives by x, by y and by time (divided by a
    reference velocity, so that all have the same units). ``average='gradient'``
    averages the gradient over the receivers before the outer product, as in the
    2016 work; ``'tensor'`` averages the outer products, the usual textbook
    form, which fails earlier in noise.
    """
    gx, gy = np.gradient(u, spacing, axis=0), np.gradient(u, spacing, axis=1)
    gt = np.gradient(u, dt, axis=2) / velocity
    g = np.stack([gx, gy, gt], axis=-1)
    if average == 'gradient':
        mean = g.mean(axis=(0, 1))
        tensor = mean[:, :, None] * mean[:, None, :]
    else:
        tensor = np.einsum('xyti,xytj->tij', g, g) / (g.shape[0] * g.shape[1])
    return uniform_filter1d(tensor, max(1, int(round(window / dt))), axis=0)


def slopes(tensor, velocity=2500.0):
    """Apparent slownesses (nt, 2), coherency (nt,) and the largest eigenvalue.

    For a plane wave ``f(t - px x - py y)`` the gradient is parallel to
    ``(-px, -py, 1)``.
    """
    values, vectors = np.linalg.eigh(tensor)
    e = vectors[:, :, -1]
    third = np.where(np.abs(e[:, 2]) < 1e-12, 1e-12, e[:, 2])
    p = -e[:, :2] / third[:, None] / velocity
    coherency = (values[:, -1] - values[:, -2]) / np.maximum(values[:, -1], 1e-300)
    return p, coherency, values[:, -1]


def stack(u, spacing, dt, p):
    """Mean of the traces after removing the plane-wave delays for slowness ``p``.

    Delays are applied in the frequency domain, so they need not be whole samples.
    """
    nx, ny, nt = u.shape
    x = (np.arange(nx) - (nx - 1) / 2) * spacing
    y = (np.arange(ny) - (ny - 1) / 2) * spacing
    delays = p[0] * x[:, None] + p[1] * y[None, :]
    f = np.fft.rfftfreq(2 * nt, dt)
    spectrum = np.fft.rfft(u, 2 * nt, axis=2) * np.exp(2j * np.pi * f * delays[:, :, None])
    return np.fft.irfft(spectrum.mean(axis=(0, 1)), 2 * nt)[:nt]


def semblance_scan(u, spacing, dt, window=0.04, p_max=4e-4, n=41):
    """The standard alternative: try a grid of slownesses, keep the most coherent."""
    grid = np.linspace(-p_max, p_max, n)
    half = int(round(window / dt / 2))
    best = (-1.0, None, None)
    energy = uniform_filter1d((u ** 2).mean(axis=(0, 1)), 2 * half + 1)
    for px in grid:
        for py in grid:
            s = stack(u, spacing, dt, (px, py))
            semblance = uniform_filter1d(s ** 2, 2 * half + 1) / np.maximum(energy, 1e-300)
            # weight by the stack energy so that quiet windows do not win
            score = semblance * uniform_filter1d(s ** 2, 2 * half + 1)
            k = int(score.argmax())
            if score[k] > best[0]:
                best = (float(score[k]), np.array([px, py]), k)
    return best[1], best[2]
