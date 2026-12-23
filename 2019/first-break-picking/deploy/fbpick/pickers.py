"""The CNN of the 2019 abstract and two classic pickers.

The windows and thresholds of the classic pickers were chosen on traces of the
kind the network is trained on, so that the comparison is fair to them.
"""
import numpy as np
import torch
from torch import nn

NOISE, FIRST_BREAK, SIGNAL = 0, 1, 2


def normalise(traces):
    """Remove the mean, divide by the peak-to-peak range (as in the abstract)."""
    x = traces - traces.mean(axis=1, keepdims=True)
    span = x.max(axis=1, keepdims=True) - x.min(axis=1, keepdims=True)
    return (x / np.maximum(span, 1e-12)).astype(np.float32)


def labels(picks, ns, half_width=1):
    """Three classes per sample: noise, first break (pick +- half_width), signal."""
    index = np.arange(ns)[None, :]
    pick = np.rint(picks)[:, None]
    out = np.where(index < pick, NOISE, SIGNAL)
    out[np.abs(index - pick) <= half_width] = FIRST_BREAK
    return out


class PickerNet(nn.Sequential):
    """``layers`` hidden convolutions (32 filters of 32 samples) and a 3-class output."""

    def __init__(self, layers=4, filters=32, kernel=32, dropout=0.5):
        blocks, channels = [], 1
        for _ in range(layers):
            blocks.append(nn.Sequential(nn.Conv1d(channels, filters, kernel, padding='same'),
                                        nn.ReLU(), nn.BatchNorm1d(filters), nn.Dropout(dropout)))
            channels = filters
        super().__init__(*blocks, nn.Conv1d(channels, 3, kernel, padding='same'))


def train(model, traces, picks, steps=600, batch=64, lr=3e-3, seed=0, log=None):
    torch.manual_seed(seed)
    x = torch.from_numpy(normalise(traces))[:, None]
    y = torch.from_numpy(labels(picks, traces.shape[1])).long()
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    schedule = torch.optim.lr_scheduler.OneCycleLR(opt, max_lr=lr, total_steps=steps)
    loss_fn = nn.CrossEntropyLoss()
    rng = np.random.default_rng(seed)
    model.train()
    for step in range(steps):
        index = torch.from_numpy(rng.integers(0, len(x), batch))
        opt.zero_grad()
        loss = loss_fn(model(x[index]), y[index])
        loss.backward()
        opt.step()
        schedule.step()
        if log and (step + 1) % 100 == 0:
            log(f'  step {step + 1}/{steps}  loss {loss.item():.4f}')
    return model


@torch.no_grad()
def cnn_pick(model, traces, batch=256):
    """Sample with the highest first-break probability."""
    model.eval()
    x = torch.from_numpy(normalise(traces))[:, None]
    return np.concatenate([model(x[i:i + batch]).softmax(1)[:, FIRST_BREAK].argmax(1).numpy()
                           for i in range(0, len(x), batch)])


def _past_mean(x, w):
    """Mean of the last ``w`` samples, or of all samples so far at the start."""
    c = np.cumsum(np.pad(x, ((0, 0), (w, 0))), axis=1)
    return (c[:, w:] - c[:, :-w]) / np.minimum(np.arange(1, x.shape[1] + 1), w)


def stalta_pick(traces, short=4, long=160, threshold=0.3):
    """Rise of the short-to-long energy ratio.

    The pick is the first sample that reaches ``threshold`` of the steepest rise
    in the trace.
    """
    e = normalise(traces).astype(float) ** 2
    ratio = _past_mean(e, short) / (_past_mean(e, long) + 1e-6)
    rise = np.gradient(ratio, axis=1)
    return (rise >= threshold * rise.max(axis=1, keepdims=True)).argmax(axis=1)


def mer_pick(traces, window=8, stabiliser=0.01, threshold=0.003):
    """Modified energy ratio: (|x| * energy ahead / energy behind) ** 3.

    The pick is the first sample that reaches ``threshold`` of the trace maximum.
    """
    x = normalise(traces).astype(float)
    e = x ** 2
    behind = _past_mean(e, window)
    ahead = _past_mean(e[:, ::-1], window)[:, ::-1]
    ratio = (np.abs(x) * ahead / (behind + stabiliser)) ** 3
    ratio[:, :window] = 0
    ratio[:, -window:] = 0
    return (ratio >= threshold * ratio.max(axis=1, keepdims=True)).argmax(axis=1)


def within(predicted, true, samples=3):
    """Share of picks no further than ``samples`` from the true ones."""
    return float((np.abs(predicted - np.rint(true)) <= samples).mean())
