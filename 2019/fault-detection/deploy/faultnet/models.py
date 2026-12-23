"""PyTorch versions of the networks in the 2019 draft (originally Keras).

All take (batch, 1, h, w) and return two-class logits (background, fault),
except ``LegacyAE``, which returns a probability map and loads the trained
2019 weights.
"""
from pathlib import Path

import numpy as np
import torch
from torch import nn

WEIGHTS = Path(__file__).resolve().parent.parent / 'weights'


def block(c_in, c_out, k=3, act=nn.ReLU, dropout=0.3):
    return nn.Sequential(nn.Conv2d(c_in, c_out, k, padding=k // 2), act(),
                         nn.BatchNorm2d(c_out), nn.Dropout(dropout))


class PlainCNN(nn.Sequential):
    """Draft model "CNN": five convolution blocks and a two-filter output."""

    def __init__(self, filters=32):
        layers = [block(1, filters)] + [block(filters, filters) for _ in range(4)]
        super().__init__(*layers, nn.Conv2d(filters, 2, 3, padding=1))


class AutoEncoder(nn.Sequential):
    """Draft model "AE": three pooling blocks, three upsampling blocks."""

    def __init__(self, f=32):
        up = lambda: nn.Upsample(scale_factor=2)
        super().__init__(
            block(1, f), nn.MaxPool2d(2),
            block(f, f), nn.MaxPool2d(2),
            block(f, f), nn.MaxPool2d(2),
            up(), block(f, f),
            up(), block(f, f),
            up(), nn.Conv2d(f, 2, 3, padding=1),
        )


class MultiScale(nn.Module):
    """Parallel 1x1, 3x3, 5x5 and 7x7 filters, concatenated."""

    def __init__(self, c_in, c_out, dropout=0.5):
        super().__init__()
        self.branches = nn.ModuleList(
            block(c_in, c_out // 4, k, nn.PReLU, dropout) for k in (1, 3, 5, 7))

    def forward(self, x):
        return torch.cat([b(x) for b in self.branches], dim=1)


class MultiScaleAE(nn.Sequential):
    """Best model of the draft: AE with two multi-size layers on top and PReLU."""

    def __init__(self, f=32):
        up = lambda: nn.Upsample(scale_factor=2)
        conv = lambda: block(f, f, 3, nn.PReLU, 0.2)
        super().__init__(
            MultiScale(1, f, 0.2), MultiScale(f, f, 0.2), nn.MaxPool2d(2),
            conv(), nn.MaxPool2d(2),
            up(), conv(),
            up(), conv(),
            nn.Conv2d(f, 2, 3, padding=1),
        )


class Dense(nn.Module):
    """Draft model "Dense": four conv+pool blocks and two fully connected layers.

    The draft used as many units as mask pixels (9216), about 95 million
    weights. ``hidden`` is reduced here so that it trains on a CPU.
    Input size is fixed to ``size`` x ``size``.
    """

    def __init__(self, size=96, hidden=512, f=32):
        super().__init__()
        self.size = size
        self.features = nn.Sequential(*[
            nn.Sequential(block(1 if i == 0 else f, f), nn.MaxPool2d(2)) for i in range(4)])
        flat = f * (size // 16) ** 2
        self.head = nn.Sequential(nn.Flatten(), nn.Linear(flat, hidden), nn.ReLU(),
                                  nn.Linear(hidden, size * size))

    def forward(self, x):
        logit = self.head(self.features(x)).view(-1, 1, self.size, self.size)
        return torch.cat([torch.zeros_like(logit), logit], dim=1)


class LegacyAE(nn.Module):
    """The autoencoder saved in 2019 (``model_faults.h5``), with its weights."""

    def __init__(self, weights=WEIGHTS / 'legacy_ae_2019.npz'):
        super().__init__()
        shapes = [(1, 32, 7), (32, 16, 5), (16, 1, 3), (1, 32, 7), (32, 16, 5), (16, 1, 3)]
        self.convs = nn.ModuleList(nn.Conv2d(i, o, k, padding=k // 2) for i, o, k in shapes)
        data = np.load(weights)
        with torch.no_grad():
            for n, conv in enumerate(self.convs):
                conv.weight.copy_(torch.from_numpy(data[f'w{n}']))
                conv.bias.copy_(torch.from_numpy(data[f'b{n}']))

    def forward(self, x):
        c = self.convs
        x = torch.max_pool2d(torch.relu(c[0](x)), 2)
        x = torch.max_pool2d(torch.relu(c[1](x)), 2)
        x = torch.relu(c[2](x))
        x = nn.functional.interpolate(torch.relu(c[3](x)), scale_factor=2)
        x = nn.functional.interpolate(torch.relu(c[4](x)), scale_factor=2)
        return torch.sigmoid(c[5](x))


def n_params(model):
    return sum(p.numel() for p in model.parameters())


@torch.no_grad()
def predict(model, images, batch=32):
    """Fault probability (n, h, w). ``Dense`` is run in a sliding window."""
    model.eval()
    x = torch.from_numpy(np.asarray(images, dtype=np.float32))[:, None]

    def run(part):
        return torch.cat([model(part[i:i + batch]).softmax(1)[:, 1]
                          for i in range(0, len(part), batch)])

    size = getattr(model, 'size', None)
    if size is None or x.shape[-2:] == (size, size):
        return run(x).numpy()

    h, w = x.shape[-2:]
    out, hits = torch.zeros(len(x), h, w), torch.zeros(h, w)
    for top in sorted({0, h - size}):
        for left in sorted({0, w - size}):
            out[:, top:top + size, left:left + size] += run(x[..., top:top + size, left:left + size])
            hits[top:top + size, left:left + size] += 1
    return (out / hits).numpy()
