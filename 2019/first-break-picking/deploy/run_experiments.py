"""Train the 4-layer picker, compare with classic pickers, check by stacking."""
import argparse
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np
import torch

from fbpick import pickers, statics, synthetic
from fbpick.synthetic import DT

HERE = Path(__file__).resolve().parent
RESULTS = HERE / 'results'
WEIGHTS = HERE / 'weights_cnn4.pt'
NOISE_LEVELS = (0.03, 0.1, 0.2, 0.3)


def get_model(retrain=False, log=print):
    model = pickers.PickerNet(layers=4)
    if WEIGHTS.exists() and not retrain:
        model.load_state_dict(torch.load(WEIGHTS, weights_only=True))
        return model
    traces, picks = synthetic.training_set(5000, seed=0)
    pickers.train(model, traces, picks, steps=900, log=log)
    torch.save(model.state_dict(), WEIGHTS)
    return model


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--retrain', action='store_true')
    args = parser.parse_args()
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)

    model = get_model(args.retrain)
    line = synthetic.line()
    methods = {'CNN': pickers.cnn_pick(model, line.traces),
               'STA/LTA': pickers.stalta_pick(line.traces),
               'modified energy ratio': pickers.mer_pick(line.traces)}
    true = np.rint(line.picks)

    estimated = {'no statics': np.zeros_like(line.statics)}
    for name, p in methods.items():
        estimated[name] = statics.estimate(line, p)
    estimated['true statics'] = line.statics - line.statics.mean()
    sections = {name: statics.stack(line, s)[0] for name, s in estimated.items()}
    best = statics.stack_power(sections['true statics'])

    lines = [f'Test line: {len(line.traces)} traces with its own near-surface model and noise.',
             '', '| picker | within 1 sample | within 3 samples | mean error, samples | statics error, ms '
             '| stack power vs true statics |', '|---|---|---|---|---|---|']
    truth = estimated['true statics']
    for name, p in methods.items():
        lines.append(f'| {name} | {pickers.within(p, line.picks, 1):.1%} '
                     f'| {pickers.within(p, line.picks, 3):.1%} | {np.abs(p - true).mean():.1f} '
                     f'| {np.sqrt(((estimated[name] - truth) ** 2).mean()) * 1000:.1f} '
                     f'| {statics.stack_power(sections[name]) / best:.2f} |')
    lines.append(f"| no statics | - | - | - | {np.sqrt((truth ** 2).mean()) * 1000:.1f} "
                 f"| {statics.stack_power(sections['no statics']) / best:.2f} |")
    lines += ['', 'Share of picks within 3 samples against the noise level (relative to the first '
              'arrival). Training saw 0.01-0.12.', '',
              '| picker | ' + ' | '.join(f'noise {v}' for v in NOISE_LEVELS) + ' |',
              '|---' * (len(NOISE_LEVELS) + 1) + '|']
    noisy = [synthetic.line(noise=v) for v in NOISE_LEVELS]
    for name, picker in (('CNN', lambda x: pickers.cnn_pick(model, x)),
                         ('STA/LTA', pickers.stalta_pick), ('modified energy ratio', pickers.mer_pick)):
        lines.append(f'| {name} | ' + ' | '.join(
            f'{pickers.within(picker(n.traces), n.picks):.1%}' for n in noisy) + ' |')
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'picking.md').write_text(text, encoding='utf-8')
    print(text)

    # three shot gathers with picks
    shots = np.unique(line.src)[[3, len(np.unique(line.src)) // 2, -4]]
    fig, axes = plt.subplots(1, 3, figsize=(13, 5.5), sharey=True)
    for ax, shot in zip(axes, shots):
        index = np.flatnonzero(line.src == shot)
        gather = pickers.normalise(line.traces[index])
        ax.imshow(gather.T, aspect='auto', cmap='gray_r', vmin=-0.4, vmax=0.4,
                  extent=(0, len(index), synthetic.NS * DT, 0))
        x = np.arange(len(index)) + 0.5
        ax.plot(x, true[index] * DT, 'g-', lw=1, label='true')
        ax.plot(x, methods['CNN'][index] * DT, 'r.', ms=4, label='CNN')
        ax.plot(x, methods['STA/LTA'][index] * DT, 'b+', ms=4, label='STA/LTA')
        ax.plot(x, methods['modified energy ratio'][index] * DT, 'mx', ms=3, label='MER')
        ax.set_ylim(0.8, 0)
        ax.set_title(f'shot at position {shot}', fontsize=9)
        ax.set_xlabel('trace')
    axes[0].set_ylabel('time, s')
    axes[0].legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(RESULTS / 'gathers.png', dpi=90)

    show = ['no statics', 'STA/LTA', 'CNN', 'true statics']
    fig, axes = plt.subplots(1, 4, figsize=(13, 4.5), sharey=True)
    clip = np.percentile(np.abs(sections['true statics']), 99)
    for ax, name in zip(axes, show):
        ax.imshow(sections[name], aspect='auto', cmap='gray_r', vmin=-clip, vmax=clip,
                  extent=(0, 1, synthetic.NS * DT, 0))
        ax.set_ylim(0.95, 0.15)
        ax.set_title(name if name.endswith('statics') else f'statics from {name} picks', fontsize=9)
        ax.set_xticks([])
    axes[0].set_ylabel('time, s')
    fig.tight_layout()
    fig.savefig(RESULTS / 'stacks.png', dpi=90)


if __name__ == '__main__':
    main()
