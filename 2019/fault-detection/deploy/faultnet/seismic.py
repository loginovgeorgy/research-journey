"""Synthetic seismic sections from velocity models.

New code. The 2019 experiments used the public F3 cube (and, for some attempts,
SOFI2D finite-difference modelling). Here a 1D convolutional model keeps the
demo self-contained.
"""
import numpy as np

from .generator import random_model


def ricker(peak_freq, dt=0.004, half_length=0.048):
    t = np.arange(-half_length, half_length + dt / 2, dt)
    a = (np.pi * peak_freq * t) ** 2
    return (1 - 2 * a) * np.exp(-a)


def section_from_velocity(velocity, rng, peak_freq=30.0, noise=0.1):
    """Velocity model -> seismic section scaled to [0, 1] (as the 2019 scaler did)."""
    impedance = velocity * 0.31 * velocity ** 0.25          # Gardner density
    refl = np.zeros_like(impedance)
    refl[1:] = (impedance[1:] - impedance[:-1]) / (impedance[1:] + impedance[:-1])
    wavelet = ricker(peak_freq)
    pad = len(wavelet) // 2
    padded = np.pad(refl, ((pad, pad), (0, 0)), mode='edge')
    section = np.stack([np.convolve(tr, wavelet, mode='valid') for tr in padded.T], axis=1)
    section += rng.normal(0, noise * section.std(), section.shape)
    return (section - section.min()) / (section.max() - section.min())


def widen(mask):
    """Make fault labels two pixels wide, as in the 2019 notebooks."""
    return np.clip(mask + np.roll(mask, -1, axis=1), 0, 1)


def make_dataset(n, shape, seed):
    """Return images (n, h, w) float32 and labels (n, h, w) uint8."""
    rng = np.random.default_rng(seed)
    images = np.empty((n, *shape), dtype=np.float32)
    labels = np.empty((n, *shape), dtype=np.uint8)
    for i in range(n):
        velocity, faults = random_model(rng, shape)
        images[i] = section_from_velocity(velocity, rng,
                                          peak_freq=rng.uniform(22, 40),
                                          noise=rng.uniform(0.03, 0.25))
        labels[i] = widen(faults) > 0.5
    return images, labels
