import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import chirplet as ch

T = np.arange(0, 0.35, 0.001)


def test_single_atom_is_recovered():
    true = [0.8, 2000, 0.3, 0.15, 35, 80, 1.0]
    atoms, residual = ch.decompose(T, ch.atom(T, true), max_atoms=1, stop=0.0)
    np.testing.assert_allclose(ch.atom(T, atoms[0]), ch.atom(T, true), atol=1e-4)
    np.testing.assert_allclose(atoms[0][[0, 3, 4]], [0.8, 0.15, 35], rtol=1e-3)


def test_overlapping_atoms():
    trace = sum(ch.atom(T, p) for p in ch.TRUE_ATOMS)
    atoms, residual = ch.decompose(T, trace, max_atoms=8, stop=0.001)
    assert (residual ** 2).sum() < 0.01 * (trace ** 2).sum()
    assert len(atoms) <= 8


def test_stops_on_an_empty_trace():
    atoms, residual = ch.decompose(T, np.zeros_like(T))
    assert atoms.shape == (0, 7) and not residual.any()
