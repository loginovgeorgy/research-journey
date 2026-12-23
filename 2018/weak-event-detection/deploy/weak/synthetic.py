"""Synthetic three-component records of weak local events in disturbed noise."""
import numpy as np

FS = 200.0      # Hz


def berlage(t, f, g):
    """Berlage wavelet starting at t = 0 (``_berlage`` of the 2018 code, causal)."""
    t = np.maximum(t, 0)
    return np.sin(2 * np.pi * f * t) * np.exp(-g * t ** 2)


def _unit(rng):
    v = rng.standard_normal(3)
    return v / np.linalg.norm(v)


def event(rng, snr):
    """A P and an S arrival: (3, n) signal, S-P time in samples.

    ``snr`` is the peak S amplitude over the standard deviation of the noise.
    """
    ts_tp = rng.uniform(0.25, 1.5)
    n = int((ts_tp + 1.0) * FS)
    t = np.arange(n) / FS
    p_dir = _unit(rng)
    s_dir = np.cross(p_dir, _unit(rng))
    s_dir /= np.linalg.norm(s_dir)
    p = berlage(t, rng.uniform(20, 45), rng.uniform(40, 150))
    s = berlage(t - ts_tp, rng.uniform(12, 30), rng.uniform(15, 60))
    out = np.outer(p_dir, p) * rng.uniform(0.35, 0.7) + np.outer(s_dir, s)
    return out * snr / np.abs(out).max(), int(ts_tp * FS)


def add_impacts(data, rng, per_minute):
    """Machinery impacts: a single arrival shaped like a wave, with no P-S pair."""
    n = data.shape[1]
    length = int(FS)
    t = np.arange(length) / FS
    for _ in range(rng.poisson(n / FS / 60 * per_minute)):
        start = rng.integers(0, n)
        wave = berlage(t, rng.uniform(12, 45), rng.uniform(15, 150)) * rng.uniform(3, 10)
        stop = min(n, start + length)
        data[:, start:stop] += np.outer(_unit(rng), wave[:stop - start])


def noise(rng, n):
    """Coloured background with hum, spikes and broad bursts."""
    white = rng.standard_normal((3, n + 8))
    background = np.array([np.convolve(c, np.ones(3) / 3, mode='same') for c in white])[:, 4:-4]
    background /= background.std()
    t = np.arange(n) / FS
    for _ in range(rng.poisson(n / FS / 60) + int(rng.random() < 0.3)):
        start = rng.integers(0, n)
        kind = rng.integers(3)
        if kind == 0:       # electrical or machine hum
            length = int(rng.uniform(2, 10) * FS)
            wave = np.sin(2 * np.pi * rng.choice([25.0, 50.0]) * t[:length] + rng.uniform(0, 6))
            wave *= np.hanning(len(wave))
        elif kind == 1:     # spikes
            wave = np.zeros(int(0.3 * FS))
            wave[rng.integers(0, len(wave), 3)] = rng.uniform(-4, 4, 3)
        else:               # slow broad burst without distinct arrivals
            length = int(rng.uniform(1, 4) * FS)
            wave = rng.standard_normal(length) * np.hanning(length) * 2
        stop = min(n, start + len(wave))
        background[:, start:stop] += rng.uniform(1, 4) * np.outer(_unit(rng), wave[:stop - start])
    return background


def add_event(data, label, start, rng, snr):
    """Add an event with its P onset at sample ``start``; mark it in ``label``.

    The marked window runs from P to the same distance after S, as in the 2021
    description of the detector.
    """
    signal, sp = event(rng, snr)
    stop = min(data.shape[1], start + signal.shape[1])
    data[:, start:stop] += signal[:, :stop - start]
    label[start:min(data.shape[1], start + 2 * sp)] = 1


def continuous(minutes=30, n_events=60, seed=1, snr=(3.0, 10.0), impacts=0.0):
    """A long record and the list of event windows (start, stop) in samples."""
    rng = np.random.default_rng(seed)
    n = int(minutes * 60 * FS)
    block = int(60 * FS)
    data = np.concatenate([noise(rng, block) for _ in range(int(np.ceil(n / block)))], axis=1)[:, :n]
    if impacts:
        add_impacts(data, rng, impacts)
    label = np.zeros(n)
    events = []
    slot = n // n_events
    for i in range(n_events):
        start = i * slot + int(rng.integers(100, slot - 800))
        mark = np.zeros(n)
        add_event(data, mark, start, rng, rng.uniform(*snr))
        where = np.flatnonzero(mark)
        events.append((int(where[0]), int(where[-1]) + 1))
        label = np.maximum(label, mark)
    return data.astype(np.float32), events
