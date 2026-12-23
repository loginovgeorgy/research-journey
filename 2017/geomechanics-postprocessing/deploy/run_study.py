"""How the receiver aperture and noise limit the inversion."""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from mtinv import circle, crack_tensor, invert, operators, principal
from mtinv.records import pick, rotate, synthetic

RESULTS = Path(__file__).resolve().parent / 'results'


def condition(half_angle, waves):
    gp, gs = operators(circle(150, np.linspace(-half_angle, half_angle, 61)))
    g = {'P': gp, 'P and S': np.vstack([gp, gs])}[waves]
    return np.linalg.cond(g / np.abs(g).max())


def tensor_error(half_angle, noise, waves, trials=20):
    """Median relative error of the tensor for a mixed source.

    61 receivers span the aperture. The noise level is the same for every
    aperture: a fraction of the peak amplitude on the full circle.
    """
    truth = crack_tensor(30, 35) * 1e9
    _, full_x, full_y = synthetic(truth, circle(150, np.arange(-180, 180, 3)))
    sigma = noise * max(np.abs(full_x).max(), np.abs(full_y).max())
    receivers = circle(150, np.linspace(-half_angle, half_angle, 61))
    errors = []
    for seed in range(trials):
        t, ux, uy = synthetic(truth, receivers)
        rng = np.random.default_rng(seed)
        ux = ux + sigma * rng.standard_normal(ux.shape)
        uy = uy + sigma * rng.standard_normal(uy.shape)
        ur, ut = rotate(ux, uy, receivers)
        ap, as_ = pick(t, ur, ut, receivers)
        solution = invert(receivers, ap, as_ if waves == 'P and S' else None)
        errors.append(np.linalg.norm(solution.m - truth) / np.linalg.norm(truth))
    return float(np.median(errors))


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    halves = np.arange(15, 181, 15)
    fig, (left, right) = plt.subplots(1, 2, figsize=(10, 3.8))
    for waves, style in (('P', 'o--'), ('P and S', 'o-')):
        left.semilogy(halves, [condition(h, waves) for h in halves], style, label=waves)
        right.semilogy(halves, [tensor_error(h, 0.05, waves) for h in halves], style, label=waves)
    left.set_ylabel('condition number')
    right.set_ylabel('relative error of the tensor, noise 5%')
    for ax in (left, right):
        ax.set_xlabel('half aperture, deg')
        ax.grid(alpha=0.3)
        ax.legend()
    fig.tight_layout()
    fig.savefig(RESULTS / 'aperture.png', dpi=100)
    plt.close(fig)
    for h in (15, 45, 90, 180):
        print(h, {w: (round(float(condition(h, w)), 1), round(tensor_error(h, 0.05, w), 3))
                  for w in ('P', 'P and S')})


if __name__ == '__main__':
    main()
