"""Reproduce the metric-sensitivity experiment of the 2019 draft (its Figure 5).

Truth is one fault dipping 85 degrees. The prediction holds a constant false
fault at 45 degrees plus a second line whose dip sweeps from 0 to 90 degrees.
"""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from faultnet.metrics import mse, scores, ssim

SIZE = 64
RESULTS = Path(__file__).resolve().parent / 'results'


def line_mask(angle, size=SIZE):
    """Line through the image centre, ``angle`` degrees from horizontal.

    ``create_mask`` from the 2019 notebook ``EAGE_conv_fnn``.
    """
    theta = np.float32(angle * np.pi / 180)
    t = np.linspace(-1, 1, 128)
    x = np.int32(np.round(0.5 * size * np.cos(theta) * t + size / 2))
    y = np.int32(np.round(0.5 * size * np.sin(theta) * t + size / 2))
    keep = (x >= 0) & (x < size) & (y >= 0) & (y < size)
    mask = np.zeros((size, size), dtype=np.uint8)
    mask[y[keep], x[keep]] = 1
    return mask


def sweep(angles=range(0, 90)):
    truth, constant = line_mask(85), line_mask(45)
    rows = []
    for angle in angles:
        pred = np.maximum(constant, line_mask(angle))
        rows.append((angle, ssim(truth, pred), scores(truth, pred)['f1'], mse(truth, pred)))
    return np.array(rows)


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    table = sweep()
    angle, s, f1, err = table.T

    fig, (left, right) = plt.subplots(1, 2, figsize=(13, 4), width_ratios=[3, 1])
    left.plot(angle, s, 'k.', label='SSIM')
    left.plot(angle, f1, 'g.', label='F1')
    left.plot(angle, err, 'b.', label='MSE')
    left.axvspan(80, 90, alpha=0.12)
    left.set_xlabel('dip of the predicted fault, degrees')
    left.set_ylabel('metric value')
    left.legend()
    left.grid(alpha=0.3)
    picture = np.ones((SIZE, SIZE, 3))
    picture[np.maximum(line_mask(45), line_mask(78)) == 1] = (0.1, 0.35, 0.8)
    picture[line_mask(85) == 1] = (0.85, 0.1, 0.1)
    right.imshow(picture, interpolation='nearest', origin='lower')
    right.set_title('red: truth, blue: prediction', fontsize=9)
    right.set_xticks([])
    right.set_yticks([])
    fig.tight_layout()
    fig.savefig(RESULTS / 'metric_sensitivity.png', dpi=110)

    for a in (0, 45, 75, 80, 83, 84, 85):
        print(f'dip {a:2d}: SSIM {s[a]:.2f}  F1 {f1[a]:.2f}  MSE {err[a]:.3f}')


if __name__ == '__main__':
    main()
