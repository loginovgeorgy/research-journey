import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from fbpick import pickers, statics, synthetic


def test_wavelet_is_causal():
    t = np.arange(-0.02, 0.1, 0.002)
    w = synthetic.wavelet(t, 30)
    assert (w[t <= 0] == 0).all() and np.abs(w).max() > 0.3


def test_labels_have_three_classes():
    y = pickers.labels(np.array([10.0]), 20)
    assert y[0, :9].tolist() == [0] * 9
    assert y[0, 9:12].tolist() == [1, 1, 1]
    assert (y[0, 12:] == 2).all()


def test_classic_pickers_find_a_clean_onset():
    t = np.arange(synthetic.NS) * synthetic.DT
    traces = synthetic.wavelet(t[None, :] - np.array([[0.2], [0.4]]), 30)
    traces = traces + 1e-3 * np.random.default_rng(0).standard_normal(traces.shape)
    for picker in (pickers.stalta_pick, pickers.mer_pick):
        assert np.abs(picker(traces) - np.array([100, 200])).max() <= 12


def test_sta_lta_has_no_spike_at_the_start():
    traces = np.random.default_rng(1).standard_normal((50, synthetic.NS))
    traces[:, 300:] *= 20
    assert np.abs(pickers.stalta_pick(traces) - 300).max() <= 10


def test_network_keeps_the_trace_length():
    import torch
    net = pickers.PickerNet(layers=2)
    assert net(torch.zeros(2, 1, 137)).shape == (2, 3, 137)


def test_statics_are_recovered_from_exact_picks():
    line = synthetic.line(n_positions=81, seed=3)
    truth = line.statics - line.statics.mean()
    estimate = statics.estimate(line, line.picks, damping=0.05)
    assert np.sqrt(((estimate - truth) ** 2).mean()) < 0.003


def test_true_statics_improve_the_stack():
    line = synthetic.line(n_positions=81, seed=3)
    with_statics = statics.stack(line, line.statics)[0]
    without = statics.stack(line, np.zeros_like(line.statics))[0]
    assert statics.stack_power(with_statics) > 1.2 * statics.stack_power(without)
