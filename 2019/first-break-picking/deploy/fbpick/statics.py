"""Surface-consistent refraction statics from first breaks, and a CMP stack.

The quality control of the 2019 work: compare stacks built with statics from
different picks.
"""
import numpy as np

from .synthetic import DT, NS, REC_STEP


def estimate(line, picks, min_offset=350.0, iterations=8, damping=0.3):
    """Statics per surface position from picks (in samples).

    Far offsets are modelled as ``a + |offset| * p + s[src] + s[rec]``; the fit is
    reweighted to reduce the influence of wrong picks.
    """
    use = np.abs(line.offsets) >= min_offset
    n = len(line.statics)
    rows = np.arange(use.sum())
    a = np.zeros((use.sum(), n + 2))
    a[:, 0] = 1
    a[:, 1] = np.abs(line.offsets[use]) / 1000
    np.add.at(a, (rows, line.src[use] + 2), 1)
    np.add.at(a, (rows, line.rec[use] + 2), 1)
    d = picks[use] * DT
    damp = np.hstack([np.zeros((n, 2)), damping * np.eye(n)])
    weight = np.ones(len(d))
    for _ in range(iterations):
        x = np.linalg.lstsq(np.vstack([a * weight[:, None], damp]),
                            np.concatenate([d * weight, np.zeros(n)]), rcond=None)[0]
        weight = np.minimum(1, 0.004 / np.maximum(np.abs(a @ x - d), 1e-9)) ** 0.5
    s = x[2:]
    return s - s.mean()


def stack(line, statics, mute=0.06):
    """NMO stack over common midpoints with the given statics removed.

    Returns (time, midpoint). The true stacking velocities are used and the
    samples before and just after the first arrivals are muted.
    """
    t = np.arange(NS) * DT
    cmp = line.src + line.rec                  # midpoint index in half steps
    bins = np.unique(cmp)
    out = np.zeros((NS, len(bins)))
    fold = np.zeros_like(out)
    t0s = [r[0] for r in line.model['reflectors']]
    vs = [r[1] for r in line.model['reflectors']]
    velocity = np.interp(t, t0s, vs)
    for trace, offset, s, r, c in zip(line.traces, line.offsets, line.src, line.rec, cmp):
        delay = statics[s] + statics[r] + 0.03
        moveout = np.sqrt(t ** 2 + (offset / velocity) ** 2)
        sample = np.interp(moveout + delay, t, trace, right=0)
        limit = (min(abs(offset) / line.model['v1'],
                     line.model['intercept'] + abs(offset) / line.model['v2']) + mute)
        live = moveout > limit
        j = np.searchsorted(bins, c)
        out[live, j] += sample[live]
        fold[live, j] += 1
    return out / np.maximum(fold, 1), bins * REC_STEP / 2


def stack_power(section, window=(0.2, 0.9)):
    a, b = int(window[0] / DT), int(window[1] / DT)
    return float((section[a:b] ** 2).mean())
