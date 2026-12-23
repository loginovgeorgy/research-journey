import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import vae


def test_output_has_the_size_of_the_input():
    net = vae.VAE(f=8)
    for size in (96, 128):
        assert net(torch.zeros(2, 1, size, size)).shape == (2, 2, size, size)


def test_latent_sampling_changes_the_output_only_when_asked():
    torch.manual_seed(0)
    net = vae.VAE(f=8).eval()
    x = torch.randn(1, 1, 96, 96)
    assert torch.equal(net(x), net(x))
    assert not torch.equal(net(x, sample=True), net(x, sample=True))


def test_mean_and_variance_are_separate_layers():
    torch.manual_seed(0)
    mean, log_variance = vae.VAE(f=8).eval().encode(torch.randn(1, 1, 96, 96))
    assert not np.allclose(mean.detach().numpy(), log_variance.detach().numpy())


def test_training_reduces_the_loss():
    images, labels = vae.make_dataset(16, (96, 96), seed=3)
    losses = []
    torch.manual_seed(0)
    vae.train(vae.VAE(f=8), images, labels, epochs=4, batch=8,
              log=lambda s: losses.append(float(s.split()[-1])))
    assert losses[-1] < losses[0]
