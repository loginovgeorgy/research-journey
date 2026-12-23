"""The fully convolutional network of the paper, a gradient baseline, scores."""
import numpy as np
import torch
from torch import nn


class BoundaryNet(nn.Sequential):
    """Four convolution layers, 16 filters of length 31 (the paper: 32)."""

    def __init__(self, curves=5, layers=4, filters=16, kernel=31):
        blocks, channels = [], curves
        for _ in range(layers - 1):
            blocks += [nn.Conv1d(channels, filters, kernel, padding=kernel // 2), nn.ReLU()]
            channels = filters
        super().__init__(*blocks, nn.Conv1d(channels, 1, kernel, padding=kernel // 2))


def inputs(curves):
    """Curves on a logarithmic scale, as in the paper."""
    return np.log10(np.maximum(curves, 0.1)).astype(np.float32)


def widen(labels, half=1):
    return (np.convolve(labels, np.ones(2 * half + 1), mode='same') > 0).astype(np.float32)


def train(model, logs, steps=1500, batch=32, length=128, lr=5e-3, seed=0, log=None):
    """``logs`` is a list of (curves, labels)."""
    torch.manual_seed(seed)
    rng = np.random.default_rng(seed)
    data = [(torch.from_numpy(inputs(c)), torch.from_numpy(widen(l))) for c, l in logs]
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    schedule = torch.optim.lr_scheduler.OneCycleLR(opt, max_lr=lr, total_steps=steps)
    loss_fn = nn.BCEWithLogitsLoss()
    for step in range(steps):
        x, y = [], []
        for _ in range(batch):
            c, l = data[rng.integers(len(data))]
            start = int(rng.integers(0, len(l) - length))
            x.append(c[:, start:start + length])
            y.append(l[start:start + length])
        opt.zero_grad()
        loss = loss_fn(model(torch.stack(x))[:, 0], torch.stack(y))
        loss.backward()
        opt.step()
        schedule.step()
        if log and (step + 1) % 300 == 0:
            log(f'  step {step + 1}/{steps}  loss {loss.item():.4f}')
    return model


@torch.no_grad()
def predict(model, curves):
    model.eval()
    return torch.sigmoid(model(torch.from_numpy(inputs(curves))[None]))[0, 0].numpy()


def gradient_score(curves):
    """Baseline: mean absolute depth derivative of the logarithmic curves."""
    g = np.abs(np.gradient(inputs(curves), axis=1)).mean(axis=0)
    return g / g.max()


def auc(labels, score):
    """Area under the ROC curve (probability that a boundary sample outranks another)."""
    order = np.argsort(score, kind='stable')
    rank = np.empty(len(score))
    rank[order] = np.arange(1, len(score) + 1)
    positive = labels > 0
    n1, n0 = positive.sum(), (~positive).sum()
    return float((rank[positive].sum() - n1 * (n1 + 1) / 2) / (n1 * n0))


def peaks(score, threshold, distance=2):
    """Samples that are the maximum of their neighbourhood and exceed the threshold."""
    found = []
    for i in np.flatnonzero(score > threshold):
        if score[i] == score[max(0, i - distance):i + distance + 1].max():
            if not found or i - found[-1] > distance:
                found.append(int(i))
    return np.array(found, int)


def match(true, found, tolerance=2):
    """Precision, recall and F1 of boundaries matched one to one within the tolerance."""
    used = np.zeros(len(true), bool)
    hits = 0
    for f in found:
        free = np.flatnonzero(~used & (np.abs(true - f) <= tolerance))
        if len(free):
            used[free[np.abs(true[free] - f).argmin()]] = True
            hits += 1
    precision = hits / max(len(found), 1)
    recall = hits / max(len(true), 1)
    return precision, recall, 2 * precision * recall / max(precision + recall, 1e-12)
