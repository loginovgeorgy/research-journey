"""Filtering, gain control, patch sampling and picking on synthetic data."""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np
from scipy.ndimage import uniform_filter1d

from sigml import picking, process

RESULTS = Path(__file__).resolve().parent / 'results'
DT = 0.002


def section(n=60, ns=500, seed=0):
    """Decaying dipping events plus low-frequency and high-frequency noise."""
    rng = np.random.default_rng(seed)
    t = np.arange(ns) * DT
    first = 0.1 + 0.003 * np.arange(n)
    x = np.zeros((n, ns))
    for delay, amp in ((0.0, 1.0), (0.18, -0.6), (0.42, 0.4), (0.6, 0.3)):
        tau = t[None, :] - (first + delay)[:, None]
        a = (np.pi * 30 * (tau - 0.02)) ** 2
        x += amp * (1 - 2 * a) * np.exp(-a)
    x *= np.exp(-3 * t)
    roll = 0.5 * np.sin(2 * np.pi * 5 * t + rng.uniform(0, 6, (n, 1)))
    return x + roll + 0.05 * rng.standard_normal((n, ns)), np.rint(first / DT).astype(int)


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    raw, onsets = section()
    filtered = process.band_pass(raw, DT, (10, 18, 60, 80))
    gained = process.rms_agc(filtered, window=101)
    # stands in for a network output: the smoothed energy of the filtered trace
    probability = uniform_filter1d(filtered ** 2, 11, axis=1)
    picks = picking.pick_threshold(probability, threshold=0.1)

    fig, axes = plt.subplots(1, 3, figsize=(12, 5), sharey=True)
    for ax, data, title in zip(axes, (raw, filtered, gained), ('input', 'band-pass 10-80 Hz', 'RMS AGC')):
        clip = np.percentile(np.abs(data), 99)
        ax.imshow(data.T, aspect='auto', cmap='gray_r', vmin=-clip, vmax=clip,
                  extent=(0, len(data), data.shape[1] * DT, 0))
        ax.set_title(title, fontsize=10)
        ax.set_xlabel('trace')
    axes[2].plot(np.arange(len(picks)) + 0.5, picks * DT, 'r.', ms=3)
    axes[0].set_ylabel('time, s')
    fig.tight_layout()
    fig.savefig(RESULTS / 'processing.png', dpi=100)
    print('picks against onsets, samples:', picking.metrics(onsets, picks))


if __name__ == '__main__':
    main()
