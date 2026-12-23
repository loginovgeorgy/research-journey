"""Variational autoencoder for fault segmentation, against the plain autoencoder.

The VAE notebook of the winter school in PyTorch. Data, the plain autoencoder
and the metrics come from the fault-detection study next door.
"""
import argparse
import sys
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np
import torch
from torch import nn

HERE = Path(__file__).resolve().parent
RESULTS = HERE / 'results'
sys.path.insert(0, str(HERE.parents[1] / 'fault-detection' / 'deploy'))

from faultnet import models                      # noqa: E402
from faultnet.metrics import scores              # noqa: E402
from faultnet.seismic import make_dataset        # noqa: E402

LATENT = 5                                       # channels of the latent map, as in the notebook


class VAE(nn.Module):
    """Encoder to a latent map at 1/8 resolution, sampling, decoder."""

    def __init__(self, f=32, latent=LATENT):
        super().__init__()
        up = lambda: nn.Upsample(scale_factor=2)
        self.encoder = nn.Sequential(
            models.block(1, f), nn.MaxPool2d(2),
            models.block(f, f), nn.MaxPool2d(2),
            models.block(f, f), nn.MaxPool2d(2))
        self.mean = nn.Conv2d(f, latent, 3, padding=1)
        self.log_variance = nn.Conv2d(f, latent, 3, padding=1)
        self.decoder = nn.Sequential(
            models.block(latent, f), up(), models.block(f, f),
            up(), models.block(f, f),
            up(), nn.Conv2d(f, 2, 3, padding=1))
        self.kl = torch.tensor(0.0)

    def encode(self, x):
        h = self.encoder(x)
        return self.mean(h), self.log_variance(h).clamp(-8, 8)

    def forward(self, x, sample=None):
        mean, log_variance = self.encode(x)
        if sample is None:
            sample = self.training
        z = mean + torch.exp(log_variance / 2) * torch.randn_like(mean) if sample else mean
        self.kl = -0.5 * (1 + log_variance - mean ** 2 - log_variance.exp()).mean()
        return self.decoder(z)


def train(model, images, labels, epochs, beta=0.02, batch=16, lr=3e-3, log=print):
    x = torch.from_numpy(images)[:, None]
    y = torch.from_numpy(labels).long()
    loss_fn = nn.CrossEntropyLoss(weight=torch.tensor([0.25, 1.0]))
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    schedule = torch.optim.lr_scheduler.OneCycleLR(
        opt, max_lr=lr, epochs=epochs, steps_per_epoch=int(np.ceil(len(x) / batch)))
    for epoch in range(epochs):
        model.train()
        total = 0.0
        for index in torch.randperm(len(x)).split(batch):
            opt.zero_grad()
            loss = loss_fn(model(x[index]), y[index])
            if isinstance(model, VAE):
                loss = loss + beta * model.kl
            loss.backward()
            opt.step()
            schedule.step()
            total += loss.item() * len(index)
        log(f'  epoch {epoch + 1}/{epochs}  loss {total / len(x):.4f}')
    return model


@torch.no_grad()
def sample_predictions(model, images, draws=16, batch=32):
    """Mean and standard deviation of the fault probability over latent samples."""
    model.eval()
    x = torch.from_numpy(images)[:, None]
    mean, std = [], []
    for part in x.split(batch):
        p = torch.stack([model(part, sample=True).softmax(1)[:, 1] for _ in range(draws)])
        mean.append(p.mean(0))
        std.append(p.std(0))
    return torch.cat(mean).numpy(), torch.cat(std).numpy()


def mean_scores(labels, prob):
    rows = [scores(t, p > 0.5) for t, p in zip(labels, prob)]
    return {k: float(np.mean([r[k] for r in rows])) for k in rows[0]}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--train', type=int, default=1500)
    parser.add_argument('--epochs', type=int, default=12)
    args = parser.parse_args()
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)

    images, labels = make_dataset(args.train, (96, 96), seed=1)
    test_images, test_labels = make_dataset(200, (128, 128), seed=2)
    nets = {}
    for name, cls in (('autoencoder', models.AutoEncoder), ('variational autoencoder', VAE)):
        print(name, flush=True)
        torch.manual_seed(0)
        nets[name] = train(cls(), images, labels, args.epochs, log=lambda s: print(s, flush=True))

    plain = models.predict(nets['autoencoder'], test_images)
    mean, std = sample_predictions(nets['variational autoencoder'], test_images)

    lines = [f'Synthetic test set: 200 sections 128x128. Training: {args.train} sections 96x96, '
             f'{args.epochs} epochs.', '',
             '| model | parameters | precision | recall | F1 | Jaccard |', '|---|---|---|---|---|---|']
    for name, prob in (('autoencoder', plain), ('variational autoencoder', mean)):
        m = mean_scores(test_labels, prob)
        lines.append(f'| {name} | {models.n_params(nets[name]):,} | {m["precision"]:.2f} '
                     f'| {m["recall"]:.2f} | {m["f1"]:.2f} | {m["jaccard"]:.2f} |')

    # does the spread over samples point at the mistakes?
    wrong = (mean > 0.5) != (test_labels > 0)
    lines += ['', 'Spread of the VAE output over 16 latent samples (standard deviation of the '
              'fault probability):', '',
              f'- where the mean prediction is right: {std[~wrong].mean():.3f}',
              f'- where it is wrong: {std[wrong].mean():.3f}']
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'comparison.md').write_text(text, encoding='utf-8')
    print(text)

    shown = 5
    rows = [('section and true faults', None), ('autoencoder', plain),
            ('VAE, mean', mean), ('VAE, spread', std)]
    fig, axes = plt.subplots(len(rows), shown, figsize=(2.3 * shown, 2.35 * len(rows)))
    for i, (title, data) in enumerate(rows):
        for j in range(shown):
            ax = axes[i, j]
            if data is std:
                ax.imshow(std[j], cmap='magma', vmin=0, vmax=np.percentile(std, 99.5))
            else:
                ax.imshow(test_images[j], cmap='gray')
                if data is None:
                    ax.contour(test_labels[j], levels=[0.5], colors='red', linewidths=0.6)
                else:
                    ax.imshow(np.ma.masked_less(data[j], 0.2), cmap='Greens', vmin=0, vmax=1)
            ax.set_xticks([])
            ax.set_yticks([])
        axes[i, 0].set_ylabel(title, fontsize=9)
    fig.tight_layout()
    fig.savefig(RESULTS / 'vae_examples.png', dpi=95)


if __name__ == '__main__':
    main()
