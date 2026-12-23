import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from weak import detectors, synthetic
from weak.synthetic import FS


def test_impacts_are_single_arrivals_in_the_noise():
    quiet, events = synthetic.continuous(2, 4, seed=5)
    noisy, same = synthetic.continuous(2, 4, seed=5, impacts=10)
    assert np.abs(noisy).max() > 3
    assert noisy.shape == quiet.shape and len(events) == len(same) == 4


def test_classic_detectors_react_to_an_onset():
    data = np.random.default_rng(0).standard_normal((3, 4000))
    data[:, 2000:2200] += 10 * np.sin(np.arange(200) / 2)
    for function in (detectors.sta_lta, detectors.mer):
        assert abs(int(np.argmax(function(data))) - 2000) < 0.5 * FS


def test_triggers_and_score():
    f = np.zeros(10000)
    f[1000:1100] = 1
    f[1150:1200] = 1        # closer than the gap: merged
    f[5000:5100] = 1
    f[8000:8005] = 1        # too short
    found = detectors.triggers(f, 0.5)
    assert found == [(1000, 1200), (5000, 5100)]
    assert detectors.score(found, [(1050, 1300)]) == (1.0, 1)
    assert detectors.score([(0, 100000)], [(1050, 1300)]) == (0.0, 1)


def test_cnn_output_matches_record_length():
    model = detectors.DetectorNet(f=4)
    data = np.zeros((3, 70001), np.float32)
    p = detectors.cnn(model, data, chunk=20000)
    assert p.shape == (70001,) and ((p >= 0) & (p <= 1)).all()


def test_network_can_learn_a_small_set():
    data, events = synthetic.continuous(3, 30, seed=4)
    data = detectors.preprocess(data)
    label = np.zeros(data.shape[1], np.float32)
    for start, stop in events:
        label[start:stop] = 1
    x = np.stack([data[:, a - 200:a + 824] for a, _ in events[1:-1]])
    y = np.stack([label[a - 200:a + 824] for a, _ in events[1:-1]])
    torch.manual_seed(0)
    model = detectors.train(detectors.DetectorNet(f=8), x, y, steps=60, batch=16)
    with torch.no_grad():
        p = torch.sigmoid(model.eval()(torch.from_numpy(x))).numpy()
    assert p[y == 1].mean() > p[y == 0].mean() + 0.2
