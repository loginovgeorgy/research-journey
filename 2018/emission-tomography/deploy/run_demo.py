"""Locate shear events with a surface array: plain, energy and mechanism stacks."""
import time
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

import tomography as tm

RESULTS = Path(__file__).resolve().parent / 'results'
DT = 0.002
SOURCE = np.array([150.0, -100.0, 1500.0])
ANGLES = (35, 90, 0)                    # vertical strike slip
METHODS = ('amplitude', 'semblance', 'energy', 'mechanism search')


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    receivers = tm.surface_array()
    moment = tm.double_couple(*ANGLES)
    axis = np.arange(-300, 301, 50.0)
    sources = tm.grid(axis, axis, [1500.0])                   # map at the known depth
    mechanism_list = tm.mechanisms(30)

    lines = [f'{len(receivers)} receivers, {len(sources)} trial points at the depth of the source, '
             f'{len(mechanism_list)} trial mechanisms. Noise is relative to the largest amplitude.', '',
             '| noise | method | location error, m | time, s |', '|---|---|---|---|']
    images = {}
    for noise in (0.1, 0.5, 1.0):
        u = tm.record(SOURCE, moment, receivers, DT, noise=noise)
        for method in METHODS:
            start = time.perf_counter()
            image, angles = tm.locate(u, sources, receivers, DT, method, mechanism_list)
            seconds = time.perf_counter() - start
            k = int(image.argmax())
            error = np.linalg.norm(sources[k] - SOURCE)
            lines.append(f'| {noise} | {method} | {error:.0f} | {seconds:.2f} |')
            print(lines[-1], flush=True)
            if noise == 0.5:
                images[method] = (image, sources[k])
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'location.md').write_text(text, encoding='utf-8')

    fig, axes = plt.subplots(1, 4, figsize=(14, 3.7))
    n = len(axis)
    for ax, (method, (image, found)) in zip(axes, images.items()):
        im = ax.imshow(image.reshape(n, n).T, origin='lower', extent=(-325, 325, -325, 325),
                       cmap='magma')
        ax.plot(*SOURCE[:2], 'c*', ms=12)
        ax.plot(*found[:2], 'w+', ms=12, mew=2)
        ax.set_title(method, fontsize=10)
        ax.set_xlabel('x, m')
        fig.colorbar(im, ax=ax, shrink=0.75)
    axes[0].set_ylabel('y, m')
    fig.tight_layout()
    fig.savefig(RESULTS / 'images.png', dpi=90)


if __name__ == '__main__':
    main()
