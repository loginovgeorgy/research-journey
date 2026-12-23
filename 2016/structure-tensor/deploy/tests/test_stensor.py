import sys
from pathlib import Path

import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import run_demo as demo
import stensor


def test_slowness_of_a_clean_plane_wave():
    u, p, arrival = demo.patch(np.random.default_rng(1), noise=0.0)
    for average in ('tensor', 'gradient'):
        tensor = stensor.structure_tensor(u, demo.SPACING, demo.DT, average=average)
        slow, coherency, largest = stensor.slopes(tensor)
        k = int((coherency * largest).argmax())
        np.testing.assert_allclose(slow[k], p, atol=1.5e-5)
        assert abs(k - arrival) < 25


def test_stack_along_the_true_slope_keeps_the_pulse():
    u, p, arrival = demo.patch(np.random.default_rng(2), noise=0.0)
    s = stensor.stack(u, demo.SPACING, demo.DT, p)
    assert s.max() == pytest.approx(1.0, abs=0.02)
    assert abs(int(s.argmax()) - arrival) <= 1


def test_semblance_scan_finds_the_slope():
    u, p, _ = demo.patch(np.random.default_rng(4), noise=0.1)
    found, _ = stensor.semblance_scan(u, demo.SPACING, demo.DT, n=21)
    assert np.linalg.norm(found - p) < 5e-5
