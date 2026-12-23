"""Four fracture-growth scenarios: synthetic records -> picking -> inversion.

The scenarios follow the 2017 study (tensile opening; opening in a rotated stress
field; mixed; shear). Records are synthetic point-source waveforms.
"""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from mtinv import Medium, circle, crack_tensor, interpret, invert, operators
from mtinv.records import pick, rotate, synthetic

RESULTS = Path(__file__).resolve().parent / 'results'
MEDIUM = Medium()
RADIUS = 150.0
NOISE = 0.05
# the main fracture runs up to the source along -y, so its plane is at 90 degrees from +x
SCENARIOS = {
    'tensile opening': dict(normal_deg=0, opening_deg=90),
    'opening, rotated 22 deg': dict(normal_deg=22, opening_deg=90),
    'mixed, plane at 120 deg': dict(normal_deg=30, opening_deg=35),
    'shear along the fracture': dict(normal_deg=0, opening_deg=0),
}
SCALE = 1e9   # moment of the unit crack, N m


def acquisition():
    """Upper half circle: the lower half is disturbed by waves along the fracture."""
    angles = np.linspace(-90, 90, 61)
    return angles, circle(RADIUS, angles)


def process(truth, noise=NOISE, seed=0):
    angles, receivers = acquisition()
    t, ux, uy = synthetic(truth, receivers, medium=MEDIUM, noise=noise,
                          rng=np.random.default_rng(seed))
    ur, ut = rotate(ux, uy, receivers)
    ap, as_ = pick(t, ur, ut, receivers, medium=MEDIUM)
    return t, ur, ut, ap, as_, invert(receivers, ap, as_, medium=MEDIUM)


def patterns(ax, ap, as_, solution):
    """Picked amplitudes (points) and the fitted source (lines), both in polar form."""
    angles, _ = acquisition()
    full = np.linspace(-180, 180, 361)
    gp, gs = operators(circle(RADIUS, full), medium=MEDIUM)
    unit = np.column_stack([np.sin(np.radians(full)), np.cos(np.radians(full))])
    at = np.column_stack([np.sin(np.radians(angles)), np.cos(np.radians(angles))])
    for g, a, colour, name in ((gp, ap, 'tab:blue', 'P'), (gs, as_, 'tab:red', 'S')):
        ax.plot(*(unit * np.abs(g @ solution.m)[:, None]).T, color=colour, lw=1, label=f'{name} fit')
        ax.plot(*(at * np.abs(a)[:, None]).T, '.', color=colour, ms=4, label=f'{name} picked')
    ax.set_aspect('equal')
    ax.set_xticks([])
    ax.set_yticks([])


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    angles, _ = acquisition()
    fig, axes = plt.subplots(len(SCENARIOS), 3, figsize=(11, 2.9 * len(SCENARIOS)),
                             gridspec_kw={'width_ratios': [1.3, 1.3, 1]})
    lines = ['| scenario | true M11, M22, M12 | estimated | error | opening angle, deg | crack planes, deg |',
             '|---|---|---|---|---|---|']
    for row, (name, spec) in zip(axes, SCENARIOS.items()):
        truth = crack_tensor(vp=MEDIUM.vp, vs=MEDIUM.vs, **spec) * SCALE
        t, ur, ut, ap, as_, solution = process(truth)
        clip = max(np.abs(ur).max(), np.abs(ut).max())
        for ax, data, title in zip(row[:2], (ur, ut), ('radial', 'transverse')):
            ax.imshow(data, aspect='auto', cmap='RdBu_r', vmin=-clip, vmax=clip,
                      extent=(angles[0], angles[-1], t[-1] * 1000, 0))
            ax.set_title(f'{name}: {title}', fontsize=9)
            ax.set_ylabel('time, ms')
            ax.set_xlabel('receiver angle, deg')
        patterns(row[2], ap, as_, solution)
        row[2].set_title('radiation patterns', fontsize=9)
        info = interpret(solution.m, MEDIUM.vp, MEDIUM.vs)
        error = np.linalg.norm(solution.m - truth) / np.linalg.norm(truth)
        planes = ' or '.join(dict.fromkeys(f'{a:.0f}' for a in info['crack_planes_deg']))
        fmt = lambda m: ', '.join(f'{v / SCALE:.2f}' for v in m)
        lines.append(f'| {name} | {fmt(truth)} | {fmt(solution.m)} | {error:.1%} '
                     f'| {info["opening_deg"]:.0f} | {planes} |')
    axes[0, 2].legend(fontsize=7, loc='lower center', ncol=2)
    fig.tight_layout()
    fig.savefig(RESULTS / 'scenarios.png', dpi=90)
    note = (f'\nReceivers: upper half circle of {RADIUS:.0f} m, noise {NOISE:.0%} of the peak. '
            'Tensors are in units of 1e9 N m.\n')
    text = '\n'.join(lines) + '\n' + note
    (RESULTS / 'scenarios.md').write_text(text, encoding='utf-8')
    print(text)
    plt.close(fig)


if __name__ == '__main__':
    main()
