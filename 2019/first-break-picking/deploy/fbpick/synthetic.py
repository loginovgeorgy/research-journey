"""Synthetic shot gathers on a 2D line with near-surface statics.

First arrivals are the direct wave or the head wave of one refractor, delayed by
surface-consistent statics of source and receiver. Reflections, ground roll and
noise follow. Explosive source: fixed polarity.
"""
from dataclasses import dataclass

import numpy as np

DT = 0.002          # s, as in the 2019 survey
NS = 512
REC_STEP = 25.0     # m
SRC_STEP = 100.0
MAX_OFFSET = 1200.0


@dataclass
class Line:
    traces: np.ndarray      # (n, NS), float32, not normalised
    picks: np.ndarray       # first-break time in samples (float)
    offsets: np.ndarray     # m, signed
    src: np.ndarray         # surface position index of the source
    rec: np.ndarray         # surface position index of the receiver
    statics: np.ndarray     # true static at every surface position, s
    model: dict


def random_model(rng):
    return {
        'v1': rng.uniform(1400, 1900),          # direct wave
        'v2': rng.uniform(2300, 3400),          # refractor
        'intercept': rng.uniform(0.03, 0.09),
        'reflectors': [(t0, rng.uniform(2200, 3200), rng.uniform(0.5, 1.2) * rng.choice([-1, 1]))
                       for t0 in np.sort(rng.uniform(0.25, 0.85, 4))],
        'noise': rng.uniform(0.01, 0.12),       # relative to the first arrival
        'freq': rng.uniform(25, 45),
        'roll_v': rng.uniform(300, 600),
        'roll_amp': rng.uniform(0.3, 2.0),
    }


def random_statics(rng, n):
    smooth = np.convolve(rng.standard_normal(n + 20), np.ones(11) / 11, mode='same')[10:-10]
    return 0.02 * smooth / max(np.abs(smooth).max(), 1e-9) + rng.uniform(-0.006, 0.006, n)


def wavelet(t, freq):
    """Causal Berlage wavelet: zero before the onset ``t = 0``."""
    t = np.maximum(t, 0)
    beta = 2.2 * freq
    w = t * np.exp(-beta * t) * np.sin(2 * np.pi * freq * t)
    return w * beta * np.e


def first_break_time(offset, model):
    x = np.abs(offset)
    return np.minimum(x / model['v1'] + 0.012, model['intercept'] + x / model['v2'])


def trace_block(offsets, delays, model, rng):
    """Traces and first-break times for given offsets and total static delays."""
    t = np.arange(NS) * DT
    n = len(offsets)
    fb = first_break_time(offsets, model) + delays
    amp = rng.uniform(0.6, 1.4, n) / (1 + np.abs(offsets) / 900)
    f = model['freq']
    u = amp[:, None] * wavelet(t - fb[:, None], f)
    for t0, v, a in model['reflectors']:
        tr = np.sqrt(t0 ** 2 + (offsets / v) ** 2) + delays
        u += (amp * a)[:, None] * wavelet(t - tr[:, None], 0.9 * f)
    roll = np.abs(offsets) / model['roll_v'] + delays
    u += (amp * model['roll_amp'])[:, None] * wavelet(t - roll[:, None], 0.35 * f)
    u += model['noise'] * 0.6 * rng.standard_normal(u.shape) / (1 + np.abs(offsets)[:, None] / 900)
    return u.astype(np.float32), (fb / DT).astype(np.float32)


def training_set(n_traces, seed=0, per_model=50):
    """Traces from many random near-surface models."""
    rng = np.random.default_rng(seed)
    traces, picks = [], []
    for _ in range(int(np.ceil(n_traces / per_model))):
        model = random_model(rng)
        offsets = rng.uniform(-MAX_OFFSET, MAX_OFFSET, per_model)
        delays = rng.uniform(-0.03, 0.05, per_model)
        u, p = trace_block(offsets, delays, model, rng)
        traces.append(u)
        picks.append(p)
    return np.concatenate(traces)[:n_traces], np.concatenate(picks)[:n_traces]


def line(n_positions=121, seed=100, noise=0.06):
    """A 2D line: a shot every SRC_STEP, receivers within MAX_OFFSET of it."""
    rng = np.random.default_rng(seed)
    model = random_model(rng)
    model['noise'] = noise
    statics = random_statics(rng, n_positions)
    step = int(SRC_STEP / REC_STEP)
    reach = int(MAX_OFFSET / REC_STEP)
    blocks = []
    for s in range(0, n_positions, step):
        r = np.arange(max(0, s - reach), min(n_positions, s + reach + 1))
        offsets = (r - s) * REC_STEP
        delays = statics[s] + statics[r] + 0.03
        u, p = trace_block(offsets, delays, model, rng)
        blocks.append((u, p, offsets, np.full(len(r), s), r))
    u, p, offsets, src, rec = (np.concatenate([b[i] for b in blocks]) for i in range(5))
    return Line(u, p, offsets, src, rec, statics, model)
