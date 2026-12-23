"""First neural networks for picking the onset of a wavelet in a noisy trace.

The winter-school exercise of 2018 in PyTorch: a fully connected network, the
same with one convolution in front, and a recurrent one. The output is a
distribution over the samples of the trace.
"""
import argparse
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np
import torch
from torch import nn

RESULTS = Path(__file__).resolve().parent / 'results'
NS = 128


def berlage(t, t0, f, g):
    """``_berlage`` of ``signal_m.py``: a decaying sine that starts at ``t0``."""
    tau = np.maximum(t - t0, 0)
    w = np.sin(2 * np.pi * f * tau) * np.exp(-g * tau ** 2)
    return w / np.maximum(np.abs(w).max(axis=-1, keepdims=True), 1e-12)


def traces(n, noise=(0.01, 0.2), seed=0, ns=NS):
    """Noisy traces and onset samples, following ``generate_data_set``."""
    rng = np.random.default_rng(seed)
    t = np.arange(ns)[None, :]
    t0 = rng.uniform(0.25 * (ns - 1), 0.8 * (ns - 1), (n, 1))
    f = rng.uniform(0.05, 0.15, (n, 1))              # cycles per sample
    g = f / rng.integers(2, 5, (n, 1))
    x = berlage(t, t0, f, g) * rng.choice([-1.0, 1.0], (n, 1))
    x = x + rng.uniform(*noise, (n, 1)) * rng.standard_normal((n, ns))
    return x.astype(np.float32), np.ceil(t0[:, 0]).astype(np.int64)


class Dense(nn.Sequential):
    def __init__(self, ns=NS):
        super().__init__(nn.Linear(ns, ns), nn.ReLU(), nn.Linear(ns, ns))


class Convolutional(nn.Module):
    """One convolution layer (32 filters of 32 samples), then the dense network."""

    def __init__(self, ns=NS):
        super().__init__()
        self.conv = nn.Conv1d(1, 32, 32)
        self.head = nn.Sequential(nn.ReLU(), nn.Flatten(), nn.Linear(32 * (ns - 31), ns),
                                  nn.ReLU(), nn.Linear(ns, ns))

    def forward(self, x):
        return self.head(self.conv(x[:, None]))


class Recurrent(nn.Module):
    """LSTM over overlapping windows of 20 samples with a step of 4."""

    def __init__(self, ns=NS, window=20, step=4, hidden=64):
        super().__init__()
        self.window, self.step = window, step
        self.lstm = nn.LSTM(window, hidden, batch_first=True)
        self.head = nn.Linear(hidden, ns)

    def forward(self, x):
        _, (state, _) = self.lstm(x.unfold(1, self.window, self.step))
        return self.head(state[-1])


MODELS = {'dense': Dense, 'convolution + dense': Convolutional, 'LSTM': Recurrent}


def train(model, x, y, epochs=12, batch=64, lr=2e-3, seed=0):
    torch.manual_seed(seed)
    x, y = torch.from_numpy(x), torch.from_numpy(y)
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    loss_fn = nn.CrossEntropyLoss()
    model.train()
    for _ in range(epochs):
        for index in torch.randperm(len(x)).split(batch):
            opt.zero_grad()
            loss_fn(model(x[index]), y[index]).backward()
            opt.step()
    return model


@torch.no_grad()
def predict(model, x):
    model.eval()
    return model(torch.from_numpy(x)).argmax(1).numpy()


def accuracy(model, noise, samples=3, n=2000, seed=123):
    x, y = traces(n, (noise, noise), seed=seed)
    return float((np.abs(predict(model, x) - y) <= samples).mean())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--traces', type=int, default=20000)
    parser.add_argument('--epochs', type=int, default=12)
    args = parser.parse_args()
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)

    x, y = traces(args.traces, seed=1)
    levels = (0.05, 0.1, 0.2, 0.35, 0.5, 0.7)
    table, trained = {}, {}
    for name, cls in MODELS.items():
        torch.manual_seed(0)
        trained[name] = train(cls(), x, y, args.epochs)
        table[name] = [accuracy(trained[name], level) for level in levels]
        print(name, np.round(table[name], 3), flush=True)

    lines = [f'Share of onsets found within 3 samples. Training: {args.traces} traces with noise '
             '0.01-0.2 of the peak; 0.35 and higher was never seen.', '',
             '| network | parameters | ' + ' | '.join(f'noise {v}' for v in levels) + ' |',
             '|---' * (len(levels) + 2) + '|']
    fig, (left, right) = plt.subplots(1, 2, figsize=(11, 4))
    for name, values in table.items():
        count = sum(p.numel() for p in trained[name].parameters())
        lines.append(f'| {name} | {count:,} | ' + ' | '.join(f'{v:.1%}' for v in values) + ' |')
        left.plot(levels, values, 'o-', label=name)
    (RESULTS / 'accuracy.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')
    left.axvspan(0.01, 0.2, alpha=0.1)
    left.set_xlabel('noise level (shaded: seen in training)')
    left.set_ylabel('share within 3 samples')
    left.grid(alpha=0.3)
    left.legend()
    xt, yt = traces(6, (0.15, 0.15), seed=7)
    picked = predict(trained['convolution + dense'], xt)
    for i, (trace, true, found) in enumerate(zip(xt, yt, picked)):
        right.plot(trace * 0.4 + i, 'k', lw=0.7)
        right.plot(true, i, 'g|', ms=18, mew=2)
        right.plot(found, i, 'rx', ms=7)
    right.set_title('convolution + dense: true (green) and picked (red)', fontsize=9)
    right.set_xlabel('sample')
    right.set_yticks([])
    fig.tight_layout()
    fig.savefig(RESULTS / 'picking.png', dpi=100)
    print('\n'.join(lines))


if __name__ == '__main__':
    main()
