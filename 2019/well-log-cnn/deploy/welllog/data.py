"""Random layered sections and their logs."""
import numpy as np

from .forward import SONDES, apparent_resistivity

STEP = 0.1          # m between recordings

# resistivity ranges, Ohm m: oil sand, water sand, shale, tight streak
LITHOTYPES = ((15.0, 30.0), (6.0, 14.0), (3.0, 7.0), (35.0, 80.0))


def section(length, rng):
    """Boundaries and resistivities of a thin-bedded section of the given length."""
    boundaries, resistivity = [], []
    z, previous = 0.0, -1
    while True:
        kind = int(rng.choice(len(LITHOTYPES), p=[0.3, 0.25, 0.35, 0.1]))
        if kind == previous:
            continue
        previous = kind
        resistivity.append(float(rng.uniform(*LITHOTYPES[kind])))
        z += 0.15 + float(rng.lognormal(np.log(0.8), 0.7))
        if z >= length:
            return np.array(boundaries), np.array(resistivity)
        boundaries.append(z)


def logs(length=200.0, seed=0, noise=0.02):
    """Depths, curves (sondes, samples), boundary labels and the section."""
    rng = np.random.default_rng(seed)
    boundaries, resistivity = section(length, rng)
    depths = np.arange(0, length, STEP)
    curves = np.array([apparent_resistivity(boundaries, resistivity, depths, s) for s in SONDES])
    curves *= np.exp(noise * rng.standard_normal(curves.shape))
    labels = np.zeros(len(depths), np.float32)
    index = np.rint(boundaries / STEP).astype(int)
    labels[index[index < len(depths)]] = 1
    return depths, curves.astype(np.float32), labels, (boundaries, resistivity)
