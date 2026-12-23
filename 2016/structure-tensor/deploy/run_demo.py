"""Slowness from the structure tensor against a semblance scan, on noisy patches."""
import time
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

import stensor

RESULTS = Path(__file__).resolve().parent / 'results'
DT, NT, SPACING, N = 0.001, 800, 8.0, 7
VELOCITY = 2500.0


def ricker(t, f=30.0):
    a = (np.pi * f * t) ** 2
    return (1 - 2 * a) * np.exp(-a)


def patch(rng, noise, ground_roll=0.0):
    """A plane wave from depth on an N x N patch, with random and coherent noise."""
    angle = np.radians(rng.uniform(10, 50))           # from vertical
    azimuth = rng.uniform(0, 2 * np.pi)
    p = np.sin(angle) / VELOCITY * np.array([np.cos(azimuth), np.sin(azimuth)])
    x = (np.arange(N) - (N - 1) / 2) * SPACING
    t = np.arange(NT) * DT
    arrival = rng.uniform(0.3, 0.5)
    delays = p[0] * x[:, None] + p[1] * x[None, :]
    u = ricker(t - arrival - delays[:, :, None])
    u = u + noise * rng.standard_normal(u.shape)
    if ground_roll:
        other = rng.uniform(0, 2 * np.pi)
        slow = (np.cos(other) * x[:, None] + np.sin(other) * x[None, :]) / 600.0
        u = u + ground_roll * ricker(t - 0.4 - slow[:, :, None], 12.0)
    return u, p, int(round(arrival / DT))


def estimate(u, method):
    """(slowness, time sample) of the event."""
    filtered = stensor.bandpass(u, DT)
    if method == 'semblance scan':
        return stensor.semblance_scan(filtered, SPACING, DT)
    average = 'tensor' if 'textbook' in method else 'gradient'
    tensor = stensor.structure_tensor(filtered, SPACING, DT, average=average)
    p, coherency, largest = stensor.slopes(tensor)
    k = int((coherency * largest).argmax())
    return p[k], k


def snr(trace, arrival):
    signal = np.abs(trace[arrival - 20:arrival + 21]).max()
    return signal / trace[:200].std()


METHODS = ('structure tensor (2016: gradient averaged first)',
           'structure tensor (textbook: products averaged)', 'semblance scan')


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    cases = (('random noise 0.3', 0.3, 0.0), ('random noise 0.6', 0.6, 0.0),
             ('random noise 1.0', 1.0, 0.0), ('noise 0.3 and ground roll', 0.3, 0.5))
    lines = [f'{N} x {N} receivers, {SPACING:.0f} m apart, 40 random events per case; noise is relative '
             'to the signal peak. An error is the length of the slowness difference.', '',
             '| case | method | median error, ms/km | stack peak / noise | time per patch, ms |',
             '|---|---|---|---|---|']
    for label, noise, roll in cases:
        rng = np.random.default_rng(0)
        patches = [patch(rng, noise, roll) for _ in range(40)]
        single = np.median([snr(stensor.bandpass(u, DT)[N // 2, N // 2], k) for u, _, k in patches])
        lines.append(f'| {label} | one trace | - | {single:.1f} | - |')
        for method in METHODS:
            errors, gains, start = [], [], time.perf_counter()
            count = 10 if method == 'semblance scan' else 40
            for u, p, arrival in patches[:count]:
                found, _ = estimate(u, method)
                errors.append(np.linalg.norm(found - p))
                gains.append(snr(stensor.stack(stensor.bandpass(u, DT), SPACING, DT, found), arrival))
            seconds = (time.perf_counter() - start) / count
            lines.append(f'| {label} | {method} | {np.median(errors) * 1e6:.0f} '
                         f'| {np.median(gains):.1f} | {seconds * 1000:.0f} |')
            print(lines[-1], flush=True)
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'comparison.md').write_text(text, encoding='utf-8')

    rng = np.random.default_rng(3)
    u, p, arrival = patch(rng, 0.6)
    filtered = stensor.bandpass(u, DT)
    tensor = stensor.structure_tensor(filtered, SPACING, DT)
    slow, coherency, largest = stensor.slopes(tensor)
    k = int((coherency * largest).argmax())
    t = np.arange(NT) * DT
    fig, axes = plt.subplots(3, 1, figsize=(10, 7), sharex=True)
    axes[0].plot(t, u[N // 2, N // 2], 'k', lw=0.6)
    axes[0].set_title('one trace of the patch (noise 0.6 of the signal peak)', fontsize=10)
    axes[1].plot(t, stensor.stack(filtered, SPACING, DT, slow[k]), 'k', lw=0.8)
    axes[1].set_title('patch stacked along the structure-tensor slope', fontsize=10)
    axes[2].plot(t, coherency * largest / (coherency * largest).max(), lw=0.8)
    axes[2].set_title('coherency x largest eigenvalue', fontsize=10)
    axes[2].set_xlabel('time, s')
    for ax in axes:
        ax.axvline(arrival * DT, color='r', lw=0.8, ls='--')
    fig.tight_layout()
    fig.savefig(RESULTS / 'patch.png', dpi=95)


if __name__ == '__main__':
    main()
