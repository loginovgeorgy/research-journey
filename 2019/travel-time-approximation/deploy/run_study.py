"""How many neurons, which activation and which inputs does the approximation need?

Every fourth receiver is used, to keep the run short.
"""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from ttnn import models, network
from ttnn.tables import Tables

RESULTS = Path(__file__).resolve().parent / 'results'
NEURONS = (2, 4, 8, 16, 32, 64)
CASES = {'1D thin layers': (models.thin_layered, network.FEATURES_1D, 10),
         '2D inhomogeneous': (models.laterally_inhomogeneous, network.FEATURES_2D, 5)}


def error_ms(tables, names, step, neurons, activation='tanh'):
    x, y = tables.samples(step, names)
    net = network.fit(network.TravelTimeNet(names, neurons, activation), x, y, iterations=600)
    fine_x, fine_t = tables.samples(2, names)
    return float(np.abs(net.predict(fine_x) - fine_t.ravel()).mean() * 1000)


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    fig, axes = plt.subplots(1, 2, figsize=(10, 3.8), sharey=True)
    lines = []
    for ax, (name, (velocity, names, step)) in zip(axes, CASES.items()):
        tables = Tables(velocity(), receiver_step=4)
        lines += [f'### {name}', '', '| activation | ' + ' | '.join(map(str, NEURONS)) + ' |',
                  '|---' * (len(NEURONS) + 1) + '|']
        for activation in ('tanh', 'relu', 'sigmoid'):
            errors = [error_ms(tables, names, step, n, activation) for n in NEURONS]
            print(name, activation, np.round(errors, 2), flush=True)
            ax.loglog(NEURONS, errors, 'o-', label=activation)
            lines.append(f'| {activation} | ' + ' | '.join(f'{e:.2f}' for e in errors) + ' |')
        lines.append('')
        ax.set_title(name)
        ax.set_xlabel('neurons in the hidden layer')
        ax.set_xticks(NEURONS, [str(n) for n in NEURONS])
        ax.minorticks_off()
        ax.grid(alpha=0.3, which='both')
        ax.legend()
        if name.startswith('2D'):
            lines += ['| inputs, 32 tanh neurons | mean error, ms |', '|---|---|']
            for inputs in (('R', 'Z'), ('R', 'Z', 'X'), ('R', 'Z', 'X', 'A')):
                e = error_ms(tables, inputs, step, 32)
                print('inputs', inputs, round(e, 2), flush=True)
                lines.append(f'| {", ".join(inputs)} | {e:.2f} |')
    axes[0].set_ylabel('mean absolute error, ms')
    fig.tight_layout()
    fig.savefig(RESULTS / 'neurons.png', dpi=100)
    (RESULTS / 'study.md').write_text(
        'Mean absolute error, ms, against the number of neurons.\n\n' + '\n'.join(lines) + '\n',
        encoding='utf-8')


if __name__ == '__main__':
    main()
