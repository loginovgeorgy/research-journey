"""From a network's output to a pick (``src/utils/predict.py``).

All functions take probabilities ``p`` of shape (traces, samples), whatever
framework produced them.
"""
import numpy as np


def _trim(p, head, tail):
    p = p.copy()
    p[:, :head] = 0
    if tail:
        p[:, -tail:] = 0
    return p


def pick_argmax(p, head=4, tail=9):
    """The most probable sample: for a network that marks the first break itself."""
    return _trim(p, head, tail).argmax(axis=1)


def pick_threshold(p, threshold=0.7, head=4, tail=9):
    """The first sample above ``threshold`` of the trace maximum."""
    p = _trim(p, head, tail)
    p = p / np.maximum(p.max(axis=1, keepdims=True), 1e-16)
    return (p > threshold).argmax(axis=1)


def pick_step(p, head=4, tail=9):
    """The steepest rise: for a network that marks everything after the arrival."""
    g = np.gradient(p, axis=1)
    return _trim(g, head + 1, tail + 1).argmax(axis=1)


def metrics(true, predicted):
    """Mean, root-mean-square and median absolute error in samples."""
    error = np.abs(np.asarray(predicted, float) - np.asarray(true, float))
    return {'mae': float(error.mean()), 'rmse': float(np.sqrt((error ** 2).mean())),
            'median': float(np.median(error))}
