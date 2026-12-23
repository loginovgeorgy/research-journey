import sys
from pathlib import Path

import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from welllog import data, detect, forward


def test_homogeneous_medium_gives_its_resistivity():
    for sonde in forward.SONDES:
        rho = forward.apparent_resistivity([10.0], [7.0, 7.0], [3.0, 9.8, 15.0], sonde)
        np.testing.assert_allclose(rho, 7.0, rtol=1e-4)


@pytest.mark.parametrize('source, receiver', [(-2.0, -1.5), (-1.5, -2.0), (-0.3, 0.7), (0.5, -0.2),
                                              (1.0, 3.0), (-0.05, -0.45), (0.0, 0.4)])
def test_two_layers_match_the_image_solution(source, receiver):
    r1, r2 = 4.0, 25.0                       # boundary at depth 0, layer 1 above it
    k = (r2 - r1) / (r2 + r1)
    d, image = abs(receiver - source), abs(receiver + source)
    if source < 0 and receiver <= 0:
        exact = r1 / (4 * np.pi) * (1 / d + k / image)
    elif source > 0 and receiver >= 0:
        exact = r2 / (4 * np.pi) * (1 / d - k / image)
    elif source == 0:
        exact = r1 * (1 + k) / (4 * np.pi * d)
    else:
        rs = r1 if source < 0 else r2
        sign = 1 if source < 0 else -1
        exact = rs / (4 * np.pi) * (1 + sign * k) / d
    got = forward.potentials([0.0], [r1, r2], [source], [receiver])[0]
    assert got == pytest.approx(exact, rel=2e-3)


def test_reciprocity_in_many_layers():
    b, r = [0.0, 0.3, 1.1, 1.4], [5.0, 40.0, 3.0, 20.0, 8.0]
    a = forward.potentials(b, r, [-0.5, 0.1], [1.2, 2.0])
    c = forward.potentials(b, r, [1.2, 2.0], [-0.5, 0.1])
    np.testing.assert_allclose(a, c, rtol=2e-3)


def test_logs_and_labels():
    depths, curves, labels, (boundaries, resistivity) = data.logs(30.0, seed=1)
    assert curves.shape == (len(forward.SONDES), len(depths))
    assert np.isfinite(curves).all() and (curves > 0).all()
    assert labels.sum() == len(boundaries) == len(resistivity) - 1


def test_scores():
    labels = np.zeros(100)
    labels[[20, 60]] = 1
    assert detect.auc(labels, labels) == 1.0
    found = detect.peaks(labels * 0.9, 0.5)
    assert found.tolist() == [20, 60]
    assert detect.match(np.array([20, 60]), np.array([21, 90])) == (0.5, 0.5, 0.5)
