"""Model wavelets and trapezoidal filters (``Signal_*.m``, ``FilterCalculate.m``)."""
import numpy as np


def ricker(t, amplitude, f, tau):
    a = (np.pi * f * (t - tau)) ** 2
    return amplitude * (1 - 2 * a) * np.exp(-a)


def berlage(t, amplitude, f, tau, alpha):
    d = np.maximum(t - tau, 0)
    w = d * np.exp(-alpha * d ** 2) * np.sin(2 * np.pi * f * d)
    peak = np.abs(w).max()
    return amplitude * w / peak if peak > 0 else w


def puzyrev(t, amplitude, f, tau, alpha, phase=0.0):
    return amplitude * np.exp(-alpha ** 2 * (t - tau) ** 2) * np.sin(2 * np.pi * f * (t - tau) + phase)


def chirplet(t, amplitude, f, tau, alpha, phase=0.0, asymmetry=0.0, chirp=0.0, skew=4.0):
    d = t - tau
    envelope = amplitude * np.exp(-alpha * (1 - asymmetry * np.tanh(skew * d)) * d ** 2)
    return envelope * np.cos(2 * np.pi * f * d + chirp * d ** 2 + phase)


def response(freq, kind, corners):
    """Amplitude response: ``band`` takes four corners, ``low`` and ``high`` two."""
    if kind == 'band':
        return np.interp(freq, corners, [0, 1, 1, 0], left=0, right=0)
    if kind == 'low':
        return np.interp(freq, corners, [1, 0])
    if kind == 'high':
        return np.interp(freq, corners, [0, 1])
    raise ValueError(f'unknown filter {kind}')


def spectrum(u, dt):
    return np.fft.rfftfreq(len(u), dt), np.abs(np.fft.rfft(u)) * dt


def apply(u, dt, kind, corners):
    """Zero-phase filtering; the trace is padded so that the ends do not wrap."""
    n = 2 * len(u)
    freq = np.fft.rfftfreq(n, dt)
    return np.fft.irfft(np.fft.rfft(u, n) * response(freq, kind, corners), n)[:len(u)]
