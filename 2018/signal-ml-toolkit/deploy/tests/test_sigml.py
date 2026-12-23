import sys
from pathlib import Path

import numpy as np
import pytest
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from sigml import losses, picking, process

DT = 0.002


def test_band_pass_keeps_the_band_and_removes_the_rest():
    t = np.arange(1000) * DT
    low, mid = np.sin(2 * np.pi * 3 * t), np.sin(2 * np.pi * 30 * t)
    out = process.band_pass(low + mid, DT, (8, 15, 60, 80))
    np.testing.assert_allclose(out, mid, atol=0.02)


def test_normalise():
    x = np.array([[1.0, 2.0, 3.0], [10.0, 0.0, -10.0]])
    np.testing.assert_allclose(process.normalise(x), [[-1, 0, 1], [1, 0, -1]])


def test_agc_levels_out_amplitudes():
    t = np.arange(4000)
    x = np.sin(t / 5) * np.exp(-t / 800)
    out = process.rms_agc(x[None, :], window=301)[0]
    assert np.std(out[500:1000]) / np.std(out[3000:3500]) == pytest.approx(1, rel=0.1)


def test_image_sample_stays_inside_the_section():
    cube = np.arange(10 * 40 * 50).reshape(10, 40, 50)
    img, mask = process.image_sample(cube, cube % 7 == 0, np.array([3, 1, 49]), size=16)
    assert img.shape == mask.shape == (16, 16)
    np.testing.assert_array_equal(img, cube[3, :16, 34:50])
    with pytest.raises(ValueError):
        process.image_sample(cube, cube, np.array([0, 0, 0]), size=64)


def test_pickers():
    p = np.zeros((2, 100))
    p[0, 30], p[1, 60] = 1, 0.8
    assert picking.pick_argmax(p).tolist() == [30, 60]
    step = (np.arange(100)[None, :] >= np.array([[25], [70]])).astype(float)
    assert np.abs(picking.pick_step(step) - [25, 70]).max() <= 1
    assert picking.pick_threshold(step).tolist() == [25, 70]
    assert picking.metrics([10, 20], [12, 20])['mae'] == 1


def test_weighted_losses():
    target = torch.tensor([1.0, 0.0])
    predicted = torch.tensor([0.5, 0.5])
    value = losses.weighted_binary_crossentropy(0.25)(predicted, target)
    assert value.item() == pytest.approx(np.log(2) * (0.75 + 0.25) / 2)
    logits = torch.tensor([[2.0, 0.0]])
    plain = losses.weighted_categorical_crossentropy([1, 1])(logits, torch.tensor([1]))
    assert plain.item() == pytest.approx(np.log(1 + np.exp(2)))
