"""Train on a coarse grid, evaluate on a fine one, then locate an event.

The two experiments of the 2019 abstract on synthetic velocity models.
"""
from pathlib import Path
import time

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

from ttnn import imaging, models, network
from ttnn.models import H
from ttnn.tables import Tables

HERE = Path(__file__).resolve().parent
RESULTS = HERE / 'results'
EVENT = (1230.0, 1460.0)     # x, z of the synthetic source, m
EXPERIMENTS = {
    '1D thin layers': dict(velocity=models.thin_layered, names=network.FEATURES_1D,
                           neurons=4, train_step=10),
    '2D inhomogeneous': dict(velocity=models.laterally_inhomogeneous, names=network.FEATURES_2D,
                             neurons=100, train_step=5),
}


def run(name, spec, log=print):
    t0 = time.time()
    tables = Tables(spec['velocity']())
    solver_seconds = time.time() - t0
    x, y = tables.samples(spec['train_step'], spec['names'])
    t0 = time.time()
    net = network.fit(network.TravelTimeNet(spec['names'], spec['neurons']), x, y, iterations=1000)
    train_seconds = time.time() - t0

    fine_x, fine_t = tables.samples(1, spec['names'])
    predicted = net.predict(fine_x).reshape(fine_t.shape)
    v = tables.constant_velocity(spec['train_step'])
    distance, _ = tables.samples(1, ('R',))
    constant = distance[..., 0] / v

    # location on a 20 m grid
    iz, ix = tables.nodes(2)
    nodes_x = network.features(ix[:, None] * H, iz[:, None] * H, tables.receiver_x[None, :],
                               spec['names'])
    true_at_event = tables.times[:, int(EVENT[1] / H), int(EVENT[0] / H)]
    u = imaging.record(true_at_event)
    fine_iz, fine_ix = tables.nodes(1)
    every_other = (fine_iz % 2 == 0) & (fine_ix % 2 == 0)
    images = {'eikonal': tables.times[:, iz, ix].T,
              'network': net.predict(nodes_x).reshape(len(iz), -1),
              'constant velocity': constant[every_other]}
    located = {}
    for key, table in images.items():
        s = imaging.stack(u, table)
        best = s.argmax()
        located[key] = (s, float(ix[best] * H), float(iz[best] * H))

    result = {
        'name': name, 'neurons': spec['neurons'], 'features': ', '.join(spec['names']),
        'train_fraction': x.shape[0] / fine_x.shape[0],
        'mae_network_ms': float(np.abs(predicted - fine_t).mean() * 1000),
        'mae_constant_ms': float(np.abs(constant - fine_t).mean() * 1000),
        'table_bytes': tables.times.nbytes, 'net_bytes': net.n_params * 4,
        'location_error_m': {k: float(np.hypot(px - EVENT[0], pz - EVENT[1]))
                             for k, (_, px, pz) in located.items()},
        'solver_seconds': solver_seconds, 'train_seconds': train_seconds,
    }
    log(f"{name}: MAE {result['mae_network_ms']:.2f} ms (constant velocity "
        f"{result['mae_constant_ms']:.2f} ms), location error {result['location_error_m']}, "
        f"solver {solver_seconds:.0f} s, training {train_seconds:.0f} s")
    return result, tables, net, located, (iz, ix), v


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    rows, figure_models, figure_images = [], [], []
    for name, spec in EXPERIMENTS.items():
        result, tables, net, located, (iz, ix), v = run(name, spec)
        rows.append(result)
        fine_x, fine_t = tables.samples(1, spec['names'])
        error = np.abs(net.predict(fine_x).reshape(fine_t.shape) - fine_t).mean(axis=1) * 1000
        figure_models.append((name, tables, error.reshape(-1, 201), v))
        figure_images.append((name, located, iz, ix))

    fig, axes = plt.subplots(2, 3, figsize=(13, 7.5))
    for row, (name, tables, error, v) in zip(axes, figure_models):
        extent = (0, 2000, 2000, 0)
        im = row[0].imshow(tables.velocity, extent=extent, cmap='viridis')
        row[0].set_title(f'{name}: velocity, m/s', fontsize=9)
        fig.colorbar(im, ax=row[0])
        im = row[1].contourf(tables.times[100], levels=20, cmap='magma', extent=(0, 2000, 0, 2000))
        row[1].invert_yaxis()
        row[1].set_aspect('equal')
        row[1].set_title('eikonal times from the middle receiver, s', fontsize=9)
        fig.colorbar(im, ax=row[1])
        im = row[2].imshow(error, extent=extent, cmap='cividis')
        row[2].set_title('network error, ms (mean over receivers)', fontsize=9)
        fig.colorbar(im, ax=row[2])
    fig.tight_layout()
    fig.savefig(RESULTS / 'approximation.png', dpi=90)

    fig, axes = plt.subplots(2, 3, figsize=(11, 7.5))
    for row, (name, located, iz, ix) in zip(axes, figure_images):
        for ax, (key, (s, px, pz)) in zip(row, located.items()):
            ax.imshow(s.reshape(len(np.unique(iz)), len(np.unique(ix))), cmap='magma',
                      extent=(0, 2000, 2000, 0))
            ax.plot(*EVENT, 'r*', ms=11)
            ax.plot(px, pz, 'w+', ms=11)
            ax.set_title(f'{name}: {key}', fontsize=9)
    fig.tight_layout()
    fig.savefig(RESULTS / 'location.png', dpi=90)

    lines = ['| model | features | neurons | training sources | MAE network, ms | MAE constant velocity, ms '
             '| location error, m: eikonal / network / constant | full table | network |',
             '|---|---|---|---|---|---|---|---|---|']
    for r in rows:
        e = r['location_error_m']
        lines.append(
            f"| {r['name']} | {r['features']} | {r['neurons']} | {r['train_fraction']:.1%} "
            f"| {r['mae_network_ms']:.2f} | {r['mae_constant_ms']:.2f} "
            f"| {e['eikonal']:.0f} / {e['network']:.0f} / {e['constant velocity']:.0f} "
            f"| {r['table_bytes'] / 1e6:.0f} MB | {r['net_bytes'] / 1e3:.1f} kB |")
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'experiments.md').write_text(text, encoding='utf-8')
    print(text)


if __name__ == '__main__':
    main()
