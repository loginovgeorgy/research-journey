"""Depth of the network and size of the training set (Table 2 of the abstract)."""
from pathlib import Path

from fbpick import pickers, synthetic

RESULTS = Path(__file__).resolve().parent / 'results'
LAYERS = (1, 2, 3, 4, 5)
SIZES = (1000, 5000, 20000)


def main():
    RESULTS.mkdir(exist_ok=True)
    # the first 384 samples hold every first arrival; cropping shortens the run
    test_x, test_p = synthetic.training_set(5000, seed=999)
    test_x = test_x[:, :384]
    sets = {n: synthetic.training_set(n, seed=0) for n in SIZES}
    sets = {n: (x[:, :384], p) for n, (x, p) in sets.items()}
    table = {}
    for layers in LAYERS:
        for n in SIZES:
            model = pickers.train(pickers.PickerNet(layers), *sets[n], steps=500)
            table[layers, n] = pickers.within(pickers.cnn_pick(model, test_x), test_p, 3)
            print(f'layers {layers}  traces {n}: {table[layers, n]:.1%}', flush=True)
    lines = ['Share of test picks within 3 samples, %; 500 training steps in every case.', '',
             '| hidden layers | ' + ' | '.join(f'{n} traces' for n in SIZES) + ' |',
             '|---' * (len(SIZES) + 1) + '|']
    for layers in LAYERS:
        lines.append(f'| {layers} | ' + ' | '.join(f'{100 * table[layers, n]:.1f}' for n in SIZES) + ' |')
    (RESULTS / 'study.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
