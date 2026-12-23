"""Recover layer anisotropy from a walkaway survey, then locate an event.

The same event is located with the fitted anisotropic model and with the best
isotropic one.
"""
import time
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from anisotropy.inversion import invert, medium, times
from raytrace.bending import Isotropic, Plane
from raytrace.location import locate

RESULTS = Path(__file__).resolve().parent / 'results'
INTERFACES = [Plane(200.0), Plane(400.0)]
TRUE = [dict(vp0=2500, vs0=1300, epsilon=0.10, delta=0.04, gamma=0.08),
        dict(vp0=3100, vs0=1700, epsilon=0.22, delta=0.09, gamma=0.18),
        dict(vp0=3600, vs0=2000, epsilon=0.06, delta=0.02, gamma=0.05)]
WELL = [(0.0, 0.0, z) for z in np.linspace(60, 560, 11)]
SHOTS = [(x, 0.0, 0.0) for x in np.linspace(25, 1000, 9)]
EVENT = np.array([430.0, 300.0, 520.0])
MONITOR = [(0.0, 0.0, z) for z in np.linspace(250, 550, 8)] + \
          [(700.0, 0.0, z) for z in np.linspace(250, 550, 8)]
NOISE = 0.0005


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    rng = np.random.default_rng(0)
    pairs = [(s, r) for s in SHOTS for r in WELL]

    fitted = {'anisotropic': [dict(), dict(), dict()], 'isotropic': [dict(), dict(), dict()]}
    report = []
    for wave, key in (('qP', 'vp0'), ('SH', 'vs0')):
        true_layers = [medium(wave, p, p) for p in TRUE]
        observed = times(pairs, INTERFACES, true_layers) + NOISE * rng.standard_normal(len(pairs))
        start = [dict(vp0=3000, vs0=1600, epsilon=0.0, delta=0.0, gamma=0.0) for _ in TRUE]
        if wave == 'SH':
            start = [{**s, 'vp0': p['vp0']} for s, p in zip(start, TRUE)]
        for label, names in (('isotropic', (key,)), ('anisotropic', None)):
            t0 = time.time()
            layers, rms = invert(observed, pairs, INTERFACES, wave, start, names=names)
            report.append((wave, label, rms))
            print(f'{wave} {label}: rms {rms * 1000:.2f} ms, {time.time() - t0:.0f} s', flush=True)
            for k in range(3):
                for n in (names or ('vp0', 'epsilon', 'delta') if wave == 'qP' else names or ('vs0', 'gamma')):
                    fitted[label][k][n] = layers[k][n]

    lines = [f'Walkaway survey: {len(SHOTS)} shots, {len(WELL)} receivers in a well, '
             f'picks with {NOISE * 1000} ms noise.', '',
             '| layer | parameter | true | anisotropic fit | isotropic fit |', '|---|---|---|---|---|']
    for k in range(3):
        for name in ('vp0', 'epsilon', 'delta', 'vs0', 'gamma'):
            f = '{:.0f}' if name.startswith('v') else '{:.3f}'
            iso = f.format(fitted['isotropic'][k][name]) if name in fitted['isotropic'][k] else '-'
            lines.append(f'| {k + 1} | {name} | {f.format(TRUE[k][name])} '
                         f'| {f.format(fitted["anisotropic"][k][name])} | {iso} |')
    lines += ['', '| wave | model | RMS residual, ms |', '|---|---|---|']
    lines += [f'| {w} | {label} | {rms * 1000:.2f} |' for w, label, rms in report]

    # locate an event with each model
    event_pairs = [(EVENT, r) for r in MONITOR]
    observed = np.concatenate([
        times(event_pairs, INTERFACES, [medium(w, p, p) for p in TRUE]) for w in ('qP', 'SH')])
    observed += 0.2 + NOISE * rng.standard_normal(len(observed))
    models = {
        'anisotropic': {w: [medium(w, {**TRUE[k], **fitted['anisotropic'][k]}, TRUE[k])
                            for k in range(3)] for w in ('qP', 'SH')},
        'isotropic': {'qP': [Isotropic(fitted['isotropic'][k]['vp0']) for k in range(3)],
                      'SH': [Isotropic(fitted['isotropic'][k]['vs0']) for k in range(3)]}}
    lines += ['', '| model used to locate the event | error, m | RMS residual, ms |', '|---|---|---|']
    located = {}
    for label, model in models.items():
        position, _, rms = locate(observed, MONITOR, INTERFACES, model, start=[300.0, 200.0, 450.0])
        located[label] = position
        lines.append(f'| {label} | {np.linalg.norm(position - EVENT):.1f} | {rms * 1000:.2f} |')
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'inversion.md').write_text(text, encoding='utf-8')
    print(text)

    fig, axes = plt.subplots(1, 3, figsize=(12.5, 4.2))
    angle = np.linspace(0, np.pi / 2, 90)
    directions = np.stack([np.sin(angle), 0 * angle, np.cos(angle)], axis=1)
    for k, colour in enumerate(('tab:blue', 'tab:orange', 'tab:green')):
        for params, style in ((TRUE[k], '-'), ({**TRUE[k], **fitted['anisotropic'][k]}, '--')):
            v = 1 / medium('qP', params, params).time_and_slowness(directions)[0]
            axes[0].plot(np.degrees(angle), v, style, color=colour,
                         label=f'layer {k + 1}' if style == '-' else None)
        axes[0].plot(np.degrees(angle), 0 * angle + fitted['isotropic'][k]['vp0'], ':', color=colour)
    axes[0].set_xlabel('ray angle from vertical, degrees')
    axes[0].set_ylabel('qP ray velocity, m/s')
    axes[0].set_title('true (solid), fitted (dashed), isotropic (dotted)', fontsize=9)
    axes[0].legend(fontsize=8)
    for ax, (i, j, names) in zip(axes[1:], ((0, 1, ('x', 'y')), (0, 2, ('x', 'depth')))):
        ax.plot(EVENT[i], EVENT[j], 'k*', ms=13, label='true')
        for label, marker in (('anisotropic', 'gx'), ('isotropic', 'r+')):
            ax.plot(located[label][i], located[label][j], marker, ms=10, mew=2, label=label)
        ax.set_xlim(EVENT[i] - 80, EVENT[i] + 80)
        ax.set_ylim(EVENT[j] - 80, EVENT[j] + 80)
        ax.set_aspect('equal')
        ax.set_xlabel(f'{names[0]}, m')
        ax.set_ylabel(f'{names[1]}, m')
        ax.grid(alpha=0.3)
    axes[2].invert_yaxis()
    axes[1].legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(RESULTS / 'inversion.png', dpi=95)


if __name__ == '__main__':
    main()
