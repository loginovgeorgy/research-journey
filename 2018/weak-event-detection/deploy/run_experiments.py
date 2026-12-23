"""Train the CNN detector and compare it with STA/LTA and MER on a long record.

Thresholds are chosen on a validation record and applied to the test record.
"""
import argparse
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np
import torch

from weak import detectors, synthetic
from weak.synthetic import FS

HERE = Path(__file__).resolve().parent
RESULTS = HERE / 'results'
WEIGHTS = HERE / 'weights.pt'
MINUTES = 60
N_EVENTS = 120
MIN_LENGTHS = (0.1, 0.3, 0.6, 1.0)


def training_set(n_windows=12000, length=1024, seed=0):
    """Windows cut from long records that were prepared exactly like the test record.

    Half of the windows are taken around events, half anywhere.
    """
    rng = np.random.default_rng(seed)
    x, y = [], []
    for record_seed in (100, 101):
        data, events = synthetic.continuous(MINUTES, 500, seed=record_seed, impacts=2.0)
        data = detectors.preprocess(data)
        label = np.zeros(data.shape[1], np.float32)
        for start, stop in events:
            label[start:stop] = 1
        for i in range(n_windows // 2):
            if i % 2:
                first = events[rng.integers(len(events))][0] - int(rng.integers(0, length - 200))
            else:
                first = int(rng.integers(0, data.shape[1] - length))
            first = int(np.clip(first, 0, data.shape[1] - length))
            x.append(data[:, first:first + length])
            y.append(label[first:first + length])
    return np.stack(x), np.stack(y)


def get_model(retrain=False, log=print):
    model = detectors.DetectorNet()
    if WEIGHTS.exists() and not retrain:
        model.load_state_dict(torch.load(WEIGHTS, weights_only=True))
        return model
    x, y = training_set()
    detectors.train(model, x, y, steps=3500, log=log)
    torch.save(model.state_dict(), WEIGHTS)
    return model


def functions(model, data):
    clean = detectors.preprocess(data)
    return {'CNN': detectors.cnn(model, clean), 'STA/LTA': detectors.sta_lta(clean),
            'MER': detectors.mer(clean)}


def thresholds(name, values):
    if name == 'CNN':
        return np.concatenate([np.linspace(0.05, 0.9, 30), 1 - np.logspace(-1.1, -5, 30)])
    return np.unique(np.quantile(values, 1 - np.logspace(-4.5, -0.8, 60)))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--retrain', action='store_true')
    args = parser.parse_args()
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    model = get_model(args.retrain)

    conditions = {'background noise, hum, bursts': 0.0, 'the same plus 2 impacts a minute': 2.0}
    lines = [f'Test records: {MINUTES} minutes, {N_EVENTS} events, S peak 3-10 times the noise level.',
             'Thresholds were chosen on another record of the same kind (best detected share minus '
             'false triggers per event).', '',
             '| noise | detector | shortest trigger, s | events detected | false triggers per hour |',
             '|---|---|---|---|---|']
    fig_c, axes_c = plt.subplots(1, 2, figsize=(11, 4.2), sharey=True)
    for ax, (condition, impacts) in zip(axes_c, conditions.items()):
        valid, valid_events = synthetic.continuous(MINUTES, N_EVENTS, seed=11, impacts=impacts)
        test, test_events = synthetic.continuous(MINUTES, N_EVENTS, seed=12, impacts=impacts)
        on_valid, on_test = functions(model, valid), functions(model, test)
        chosen = {}
        for name in on_test:
            # threshold and shortest trigger are chosen for every detector alike
            options = []
            for length in MIN_LENGTHS:
                for t, recall, false in detectors.curve(on_valid[name], valid_events,
                                                        thresholds(name, on_valid[name]),
                                                        min_length=length):
                    options.append((recall - false / len(valid_events), t, length))
            _, best, length = max(options)
            chosen[name] = best
            found = detectors.triggers(on_test[name], best, min_length=length)
            recall, false = detectors.score(found, test_events)
            lines.append(f'| {condition} | {name} | {length} | {recall:.1%} | {false * 60 / MINUTES:.0f} |')
            t = detectors.curve(on_test[name], test_events, thresholds(name, on_test[name]),
                                min_length=length)
            # best share detected for no more than this many false triggers
            t = t[np.lexsort((-t[:, 1], t[:, 2]))]
            ax.step(t[:, 2] * 60 / MINUTES, np.maximum.accumulate(t[:, 1]), where='post', label=name)
        ax.set_title(condition, fontsize=10)
        ax.set_xlim(-2, 200)
        ax.set_ylim(0, 1.02)
        ax.set_xlabel('false triggers per hour')
        ax.grid(alpha=0.3)
        ax.legend()
    axes_c[0].set_ylabel('share of events detected')
    fig_c.tight_layout()
    fig_c.savefig(RESULTS / 'detection_curves.png', dpi=100)
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'detection.md').write_text(text, encoding='utf-8')
    print(text)

    # one minute of the last (noisier) test record with the three detection functions
    a, b = 0, int(60 * FS)
    t = np.arange(a, b) / FS
    fig, axes = plt.subplots(6, 1, figsize=(12, 8), sharex=True)
    for ax, trace, name in zip(axes, test[:, a:b], 'ZNE'):
        ax.plot(t, trace, 'k', lw=0.5)
        ax.set_ylabel(name)
    for ax, (name, values) in zip(axes[3:], on_test.items()):
        ax.plot(t, values[a:b], lw=0.8)
        ax.axhline(chosen[name], color='r', lw=0.8, ls='--')
        ax.set_ylabel(name)
    for ax in axes:
        for start, stop in test_events:
            if start < b:
                ax.axvspan(start / FS, stop / FS, color='tab:green', alpha=0.15)
    axes[-1].set_xlabel('time, s (green: true events)')
    fig.tight_layout()
    fig.savefig(RESULTS / 'record.png', dpi=90)


if __name__ == '__main__':
    main()
