"""Synthetic velocity models on the grid of the 2019 study: 2 x 2 km, 10 m step."""
import numpy as np

H = 10.0        # grid step, m
N = 201         # nodes per side


def thin_layered(n=N, seed=1):
    """1D model: layers 40-120 m thick, velocity growing with depth with jumps."""
    rng = np.random.default_rng(seed)
    v = np.empty(n)
    top = 0
    while top < n:
        thick = int(rng.integers(4, 13))
        v[top:top + thick] = 2000 + 7.5 * top + rng.uniform(-300, 300)
        top += thick
    return np.repeat(v[:, None], n, axis=1)


def laterally_inhomogeneous(n=N):
    """2D model: curved layers, a slow lens and a lateral gradient."""
    z, x = np.mgrid[0:n, 0:n] * H
    bend = 120 * np.sin(2 * np.pi * x / 1600) + 0.12 * x
    depth = z + bend
    v = np.select([depth < 500, depth < 900, depth < 1400], [2200.0, 2900.0, 3400.0], 4300.0)
    v = v + 0.25 * x
    lens = ((x - 650) / 350) ** 2 + ((z - 1000) / 180) ** 2 < 1
    v[lens] -= 700
    return v
