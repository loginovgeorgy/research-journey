"""Detection functions, triggering and scoring."""
import numpy as np
import torch
from scipy.ndimage import uniform_filter1d
from scipy.signal import butter, sosfiltfilt
from torch import nn

from .synthetic import FS


def bandpass(data, low=10.0, high=80.0):
    sos = butter(4, [low, high], btype='bandpass', fs=FS, output='sos')
    return sosfiltfilt(sos, data, axis=-1)


def running_normalise(data, seconds=100.0):
    """Remove the mean and divide by the running standard deviation.

    Makes the input independent of the noise level of a station.
    """
    w = int(seconds * FS)
    data = data - uniform_filter1d(data, w, axis=-1)
    power = uniform_filter1d(data ** 2, w, axis=-1).sum(axis=0) / 3
    return (data / np.sqrt(power + 1e-12)).astype(np.float32)


def preprocess(data):
    return running_normalise(bandpass(data))


def _energy(data):
    return (data ** 2).sum(axis=0)


def sta_lta(data, short=0.2, long=5.0):
    """Ratio of short to long trailing averages of the energy."""
    e = _energy(data)
    ns, nl = int(short * FS), int(long * FS)
    sta = uniform_filter1d(e, ns, origin=(ns - 1) // 2)
    lta = uniform_filter1d(e, nl, origin=(nl - 1) // 2)
    return sta / (lta + 1e-9)


def mer(data, window=0.5):
    """Modified energy ratio: (amplitude * energy ahead / energy behind) ** 3."""
    e = _energy(data)
    w = int(window * FS)
    behind = uniform_filter1d(e, w, origin=(w - 1) // 2)
    ahead = uniform_filter1d(e, w, origin=-(w // 2))
    return (np.sqrt(e) * ahead / (behind + 1e-9)) ** 3


class DetectorNet(nn.Module):
    """Fully convolutional encoder-decoder: three components in, probability out."""

    def __init__(self, f=16):
        super().__init__()

        def block(a, b, k, dilation=1):
            return nn.Sequential(nn.Conv1d(a, b, k, padding=k // 2 * dilation, dilation=dilation),
                                 nn.BatchNorm1d(b), nn.ReLU())

        self.encoder = nn.Sequential(block(3, f, 31), nn.MaxPool1d(4), block(f, 2 * f, 15),
                                     nn.MaxPool1d(4), block(2 * f, 2 * f, 7),
                                     # dilated: the output has to see both P and S, seconds apart
                                     block(2 * f, 2 * f, 7, 2), block(2 * f, 2 * f, 7, 4))
        self.decoder = nn.Sequential(nn.Upsample(scale_factor=4), block(2 * f, f, 15),
                                     nn.Upsample(scale_factor=4), block(f, f, 15),
                                     nn.Conv1d(f, 1, 15, padding=7))

    def forward(self, x):
        return self.decoder(self.encoder(x))[:, 0]


def train(model, x, y, steps=700, batch=32, lr=4e-3, seed=0, log=None):
    torch.manual_seed(seed)
    x = torch.from_numpy(x)
    y = torch.from_numpy(y)
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    schedule = torch.optim.lr_scheduler.OneCycleLR(opt, max_lr=lr, total_steps=steps)
    loss_fn = nn.BCEWithLogitsLoss()
    rng = np.random.default_rng(seed)
    model.train()
    for step in range(steps):
        i = torch.from_numpy(rng.integers(0, len(x), batch))
        opt.zero_grad()
        loss = loss_fn(model(x[i]), y[i])
        loss.backward()
        opt.step()
        schedule.step()
        if log and (step + 1) % 100 == 0:
            log(f'  step {step + 1}/{steps}  loss {loss.item():.4f}')
    return model


@torch.no_grad()
def cnn(model, data, chunk=65536, margin=512):
    """Probability for every sample of a long record, in overlapping chunks."""
    model.eval()
    n = data.shape[1]
    out = np.zeros(n, np.float32)
    for start in range(0, n, chunk):
        a, b = max(0, start - margin), min(n, start + chunk + margin)
        piece = torch.from_numpy(data[:, a:b])[None]
        piece = nn.functional.pad(piece, (0, (16 - piece.shape[2] % 16) % 16))
        p = torch.sigmoid(model(piece))[0, :b - a].numpy()
        keep = min(chunk, n - start)
        out[start:start + keep] = p[start - a:start - a + keep]
    return out


def triggers(function, threshold, min_length=0.1, gap=1.0):
    """Intervals where the function exceeds the threshold; close ones are merged."""
    above = np.flatnonzero(function > threshold)
    if not len(above):
        return []
    cut = np.flatnonzero(np.diff(above) > gap * FS)
    starts = above[np.concatenate([[0], cut + 1])]
    stops = above[np.concatenate([cut, [len(above) - 1]])] + 1
    return [(int(a), int(b)) for a, b in zip(starts, stops) if b - a >= min_length * FS]


def score(found, events, tolerance=0.3, longest=10.0):
    """(share of events detected, number of false triggers).

    A trigger longer than ``longest`` seconds detects nothing and is false:
    otherwise a trigger over the whole record would find every event.
    """
    pad = tolerance * FS
    usable = [(a, b) for a, b in found if b - a <= longest * FS]
    hit = [any(a < stop + pad and b > start - pad for a, b in usable) for start, stop in events]
    false = sum(not any(a < stop + pad and b > start - pad for start, stop in events) for a, b in usable)
    return float(np.mean(hit)), int(false + len(found) - len(usable))


def curve(function, events, thresholds, **kwargs):
    """Score for every threshold: array of (threshold, recall, false triggers)."""
    return np.array([(t, *score(triggers(function, t, **kwargs), events)) for t in thresholds])
