"""Invert records written by the geomechanical simulator (UX_n.dat, Uy_n.dat, XY_n.dat).

    python run_records.py FOLDER N --source X Y --aperture 90

The P and S windows are centred on the straight-ray arrival times; check them
against the records and adjust --freq if needed.
"""
import argparse

import numpy as np

from mtinv import Medium, directions, interpret, invert
from mtinv.records import detrend, pick, read_simulation, rotate


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('folder')
    parser.add_argument('n', type=int, help='number of the receiver contour')
    parser.add_argument('--source', type=float, nargs=2,
                        help='crack tip, grid coordinates; default: centre of the receivers')
    parser.add_argument('--aperture', type=float, default=180,
                        help='keep receivers within this angle of the +y axis')
    parser.add_argument('--vp', type=float, default=6000)
    parser.add_argument('--vs', type=float, default=3340)
    parser.add_argument('--rho', type=float, default=2000)
    parser.add_argument('--freq', type=float, default=200, help='dominant frequency, Hz')
    parser.add_argument('--picking', choices=['common', 'peak'], default='common')
    args = parser.parse_args(argv)

    t, ux, uy, receivers = read_simulation(args.folder, args.n)
    source = np.array(args.source) if args.source else receivers.mean(axis=0)
    medium = Medium(args.vp, args.vs, args.rho)
    n, _, _ = directions(receivers, source)
    keep = np.degrees(np.arccos(np.clip(n[:, 1], -1, 1))) <= args.aperture + 1e-6
    receivers, ux, uy = receivers[keep], ux[:, keep], uy[:, keep]
    ur, ut = map(detrend, rotate(ux, uy, receivers, source))
    ap, as_ = pick(t, ur, ut, receivers, source, medium, args.freq, method=args.picking)
    solution = invert(receivers, ap, as_, source, medium)
    print(f'receivers used: {len(receivers)}')
    print('M11, M22, M12:', ' '.join(f'{v:.4g}' for v in solution.m))
    print('std errors:   ', ' '.join(f'{v:.2g}' for v in solution.std))
    print(f'misfit {solution.misfit:.2f}, condition number {solution.condition:.1f}')
    for key, value in interpret(solution.m, args.vp, args.vs).items():
        print(f'{key}: {value}')
    return solution


if __name__ == '__main__':
    main()
