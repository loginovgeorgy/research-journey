"""Migration-type location of a microseismic event (equation 1 of the abstract)."""
import numpy as np

DT = 0.002


def berlage(t, freq=30.0, n=2, beta=90.0):
    t = np.maximum(t, 0)
    w = t ** n * np.exp(-beta * t) * np.sin(2 * np.pi * freq * t)
    peak = (n / beta) ** n * np.exp(-n)
    return w / peak


def record(times, origin=0.1, duration=1.4, noise=0.05, seed=0):
    """Traces (receivers, samples) of one event with arrival times ``times``."""
    t = np.arange(0, duration, DT)
    u = berlage(t[None, :] - origin - times[:, None])
    return u + noise * np.abs(u).max() * np.random.default_rng(seed).standard_normal(u.shape)


def stack(u, tables, max_origin=0.3, chunk=500):
    """``S(node) = max_t |sum_r u_r(t + tau(node, r))|`` for every node.

    ``tables`` is (nodes, receivers) travel times in seconds.
    """
    receivers, samples = u.shape
    starts = np.arange(int(max_origin / DT))
    shift = np.rint(tables / DT).astype(np.int64)
    out = np.empty(len(tables))
    rows = np.arange(receivers)[None, :, None]
    for a in range(0, len(tables), chunk):
        index = np.minimum(shift[a:a + chunk, :, None] + starts, samples - 1)
        out[a:a + chunk] = np.abs(u[rows, index].sum(axis=1)).max(axis=1)
    return out
