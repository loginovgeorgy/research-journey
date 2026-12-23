"""Rays in a three-layer model and location of a source from two receiver sets."""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from raytrace.bending import Isotropic, Plane, trace
from raytrace.location import locate, times_and_gradients

RESULTS = Path(__file__).resolve().parent / 'results'

# velocities of Example_RT_3D.m
INTERFACES = [Plane(200.0), Plane(400.0)]
MODELS = {'P': [Isotropic(v) for v in (2500.0, 3000.0, 3500.0)],
          'S': [Isotropic(v) for v in (1362.09, 1634.32, 1847.81)]}
SOURCE = np.array([420.0, 260.0, 470.0])
ONE_WELL = [(0.0, 0.0, z) for z in np.linspace(120, 420, 11)]
TWO_WELLS = ONE_WELL + [(650.0, -50.0, z) for z in np.linspace(120, 420, 11)]


def cloud(receivers, trials=200, noise=0.0005, seed=0):
    """Locations from noisy times.

    Each trial linearises the problem at the true source: enough to see the
    shape of the uncertainty without tracing rays hundreds of times.
    """
    rng = np.random.default_rng(seed)
    _, g = times_and_gradients(SOURCE, receivers, INTERFACES, MODELS)
    jacobian = np.hstack([g, np.ones((len(g), 1))])
    errors = noise * rng.standard_normal((trials, len(g)))
    # rcond drops the direction that the data do not constrain at all
    return SOURCE + np.linalg.lstsq(jacobian, errors.T, rcond=1e-6)[0][:3].T


def distance_and_depth(points):
    return np.stack([np.hypot(points[..., 0], points[..., 1]), points[..., 2]], axis=-1)


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    fig, axes = plt.subplots(1, 3, figsize=(13, 4.3))
    for receiver in TWO_WELLS:
        for name, colour in (('P', 'tab:red'), ('S', 'tab:blue')):
            ray = trace(SOURCE, receiver, INTERFACES, MODELS[name])
            radial = np.hypot(ray.points[:, 0], ray.points[:, 1])
            axes[0].plot(radial, ray.points[:, 2], color=colour, lw=0.6)
    for plane in INTERFACES:
        axes[0].axhline(plane.depth, color='k', lw=0.8)
    axes[0].plot(np.hypot(*SOURCE[:2]), SOURCE[2], 'k*', ms=12)
    axes[0].invert_yaxis()
    axes[0].set_xlabel('distance from the origin, m')
    axes[0].set_ylabel('depth, m')
    axes[0].set_title('P rays (red) and S rays (blue)', fontsize=10)

    rng = np.random.default_rng(1)
    lines = ['Source at (420, 260, 470) m, P and S picks with 0.5 ms noise, origin time unknown.', '',
             '| receivers | error in distance and depth, m | azimuth | 90% of linearised trials '
             'within, m (distance, depth) |', '|---|---|---|---|']
    for ax, (label, receivers) in zip(axes[1:], (('one vertical well', ONE_WELL),
                                                  ('two vertical wells', TWO_WELLS))):
        times, _ = times_and_gradients(SOURCE, receivers, INTERFACES, MODELS)
        observed = times + 0.25 + 0.0005 * rng.standard_normal(len(times))
        position, _, _ = locate(observed, receivers, INTERFACES, MODELS, start=[300.0, 150.0, 350.0])
        points = cloud(receivers)
        spread = np.quantile(np.linalg.norm(distance_and_depth(points) - distance_and_depth(SOURCE),
                                            axis=1), 0.9)
        error = np.linalg.norm(distance_and_depth(position) - distance_and_depth(SOURCE))
        turn = np.degrees(np.arctan2(position[1], position[0]) - np.arctan2(SOURCE[1], SOURCE[0]))
        azimuth = 'not determined' if label.startswith('one') else f'error {abs(turn):.2f} deg'
        lines.append(f'| {label} | {error:.1f} | {azimuth} | {spread:.1f} |')
        ax.plot(points[:, 0], points[:, 1], '.', ms=3)
        ax.plot(*SOURCE[:2], 'k*', ms=11)
        ax.plot([r[0] for r in receivers], [r[1] for r in receivers], 'ks', ms=5)
        ax.plot(*position[:2], 'r+', ms=12, mew=2)
        circle = np.linspace(0, 2 * np.pi, 200)
        if label.startswith('one'):
            radius = np.hypot(*SOURCE[:2])
            ax.plot(radius * np.cos(circle), radius * np.sin(circle), 'k:', lw=0.8)
        ax.set_aspect('equal')
        ax.set_xlim(-550, 700)
        ax.set_ylim(-550, 600)
        ax.set_title(f'map view, {label}', fontsize=10)
        ax.set_xlabel('x, m')
    fig.tight_layout()
    fig.savefig(RESULTS / 'location.png', dpi=95)
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'location.md').write_text(text, encoding='utf-8')
    print(text)


if __name__ == '__main__':
    main()
