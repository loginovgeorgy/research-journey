import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import first_steps as fs


def test_onset_is_where_the_wavelet_starts():
    x, y = fs.traces(20, noise=(0, 0), seed=1)
    for trace, onset in zip(x, y):
        assert (trace[:onset] == 0).all()
        assert np.abs(trace[onset:onset + 4]).max() > 0.2


def test_models_give_one_score_per_sample():
    x = torch.zeros(3, fs.NS)
    for cls in fs.MODELS.values():
        assert cls()(x).shape == (3, fs.NS)


def test_dense_network_learns_on_a_small_set():
    x, y = fs.traces(3000, seed=2)
    torch.manual_seed(0)
    model = fs.train(fs.Dense(), x, y, epochs=8)
    assert (np.abs(fs.predict(model, x[:500]) - y[:500]) <= 3).mean() > 0.5
