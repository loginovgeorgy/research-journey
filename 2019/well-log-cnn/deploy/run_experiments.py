"""Train on five synthetic sections, test on a sixth, compare with a gradient method."""
import argparse
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np
import torch

from welllog import data, detect
from welllog.forward import SONDES

HERE = Path(__file__).resolve().parent
RESULTS = HERE / 'results'
WEIGHTS = HERE / 'weights.pt'
THRESHOLDS = np.linspace(0.03, 0.9, 30)


def get_model(retrain=False, log=print):
    model = detect.BoundaryNet()
    if WEIGHTS.exists() and not retrain:
        model.load_state_dict(torch.load(WEIGHTS, weights_only=True))
        return model
    sections = [data.logs(200.0, seed=s)[1:3] for s in range(1, 6)]
    detect.train(model, sections, log=log)
    torch.save(model.state_dict(), WEIGHTS)
    return model


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--retrain', action='store_true')
    args = parser.parse_args()
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    model = get_model(args.retrain)

    _, v_curves, v_labels, v_section = data.logs(200.0, seed=20)
    depths, curves, labels, (boundaries, resistivity) = data.logs(200.0, seed=21)
    methods = {'CNN': lambda c: detect.predict(model, c), 'gradient of the curves': detect.gradient_score}
    truth = np.flatnonzero(labels)
    lines = [f'Test section: 200 m, {len(truth)} boundaries, not used in training. Thresholds chosen '
             'on another section.', '',
             '| method | ROC AUC per sample | boundaries found (within 0.2 m) | correct among picked | F1 |',
             '|---|---|---|---|---|']
    scores, picked = {}, {}
    for name, method in methods.items():
        v_score = method(v_curves)
        best = max(THRESHOLDS, key=lambda t: detect.match(np.flatnonzero(v_labels),
                                                          detect.peaks(v_score, t))[2])
        scores[name] = method(curves)
        picked[name] = detect.peaks(scores[name], best)
        precision, recall, f1 = detect.match(truth, picked[name])
        lines.append(f'| {name} | {detect.auc(detect.widen(labels), scores[name]):.3f} '
                     f'| {recall:.0%} | {precision:.0%} | {f1:.2f} |')

    # thin beds are the hard case
    thickness = np.diff(boundaries)
    thin_edges = np.flatnonzero(thickness < 0.5)
    thin = np.unique(np.concatenate([thin_edges, thin_edges + 1]))
    thin_samples = np.rint(boundaries[thin] / data.STEP).astype(int)
    lines += ['', f'Boundaries of beds thinner than 0.5 m ({len(thin_samples)}):', '']
    for name, found in picked.items():
        hit = np.mean([np.min(np.abs(found - t)) <= 2 for t in thin_samples])
        lines.append(f'- {name}: {hit:.0%} found')
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'boundaries.md').write_text(text, encoding='utf-8')
    print(text)

    window = (depths >= 40) & (depths < 60)
    fig, axes = plt.subplots(1, 4, figsize=(11, 8), sharey=True,
                             gridspec_kw={'width_ratios': [1, 2.4, 1, 1]})
    edges = np.concatenate([[0], boundaries, [depths[-1]]])
    axes[0].step(np.repeat(resistivity, 2), np.repeat(edges, 2)[1:-1], 'k')
    axes[0].set_xscale('log')
    axes[0].set_title('section, Ohm m', fontsize=9)
    for name, curve in zip(SONDES, curves):
        axes[1].plot(curve[window], depths[window], lw=0.9, label=name)
    axes[1].set_xscale('log')
    axes[1].set_title('apparent resistivity, Ohm m', fontsize=9)
    axes[1].legend(fontsize=7)
    for ax, (name, score) in zip(axes[2:], scores.items()):
        ax.plot(score[window], depths[window], 'tab:red', lw=0.9)
        found = picked[name][(depths[picked[name]] >= 40) & (depths[picked[name]] < 60)]
        ax.plot(score[found], depths[found], 'ko', ms=4)
        ax.set_title(name, fontsize=9)
    for ax in axes:
        for b in boundaries[(boundaries >= 40) & (boundaries < 60)]:
            ax.axhline(b, color='gray', lw=0.6, alpha=0.5)
    for ax, ticks in ((axes[0], (5, 20, 60)), (axes[1], (2, 5, 10, 20, 50))):
        ax.minorticks_off()
        ax.set_xticks(ticks, [str(t) for t in ticks])
    axes[0].set_ylim(60, 40)
    axes[0].set_ylabel('depth, m')
    fig.tight_layout()
    fig.savefig(RESULTS / 'section.png', dpi=95)


if __name__ == '__main__':
    main()
