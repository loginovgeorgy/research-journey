import sys
from pathlib import Path

import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from mtinv import (Medium, circle, crack_tensor, interpret, invert, invert_magnitudes,
                   invert_with_vs, matrix, operators)
from mtinv.records import pick, read_simulation, rotate, synthetic

TRUTH = crack_tensor(30, 35) * 1e9
RECEIVERS = circle(150, np.linspace(-90, 90, 61))


def displacement_full(m, receivers, medium=Medium()):
    """Index-by-index form of F_ISO_AMG.m, as an independent check."""
    out_p, out_s = np.zeros((len(receivers), 2)), np.zeros((len(receivers), 2))
    full = matrix(m)
    for j, x in enumerate(receivers):
        r = np.linalg.norm(x)
        n = x / r
        kp = 4 * np.pi * medium.rho * medium.vp ** 3 * np.sqrt(r)
        ks = 4 * np.pi * medium.rho * medium.vs ** 3 * np.sqrt(r)
        for i in range(2):
            for k in range(2):
                for l in range(2):
                    out_p[j, i] += full[k, l] * n[i] * n[k] * n[l] / kp
                    out_s[j, i] -= full[k, l] * (n[i] * n[k] - (i == k)) * n[l] / ks
    return out_p, out_s


def test_operator_matches_the_matlab_formulas():
    gp, gs = operators(RECEIVERS)
    n = RECEIVERS / np.linalg.norm(RECEIVERS, axis=1)[:, None]
    t = np.column_stack([n[:, 1], -n[:, 0]])
    p, s = displacement_full(TRUTH, RECEIVERS)
    np.testing.assert_allclose((gp @ TRUTH)[:, None] * n, p, atol=1e-20)
    np.testing.assert_allclose((gs @ TRUTH)[:, None] * t, s, atol=1e-20)


def test_exact_amplitudes_are_inverted_exactly():
    gp, gs = operators(RECEIVERS)
    solution = invert(RECEIVERS, gp @ TRUTH, gs @ TRUTH)
    np.testing.assert_allclose(solution.m, TRUTH, rtol=1e-9)
    assert solution.misfit < 1e-9


def test_s_waves_do_not_see_the_isotropic_part():
    _, gs = operators(RECEIVERS)
    np.testing.assert_allclose(gs @ np.array([1.0, 1.0, 0.0]), 0, atol=1e-30)
    assert np.linalg.matrix_rank(gs / np.abs(gs).max()) == 2


def test_magnitudes_recover_the_tensor_up_to_sign():
    gp, gs = operators(RECEIVERS)
    solution = invert_magnitudes(RECEIVERS, np.abs(gp @ TRUTH), np.abs(gs @ TRUTH))
    np.testing.assert_allclose(solution.m, TRUTH, rtol=1e-6)


def test_vs_is_estimated():
    gp, gs = operators(RECEIVERS, medium=Medium(vs=3000))
    solution = invert_with_vs(RECEIVERS, gp @ TRUTH, gs @ TRUTH, medium=Medium(vs=3340))
    assert solution.vs == pytest.approx(3000, rel=1e-4)
    np.testing.assert_allclose(solution.m, TRUTH, rtol=1e-4)


@pytest.mark.parametrize('normal, opening', [(0, 90), (22, 90), (30, 35), (0, 0), (75, 10)])
def test_crack_orientation_is_recovered(normal, opening):
    info = interpret(crack_tensor(normal, opening))
    assert info['single_crack']
    assert info['opening_deg'] == pytest.approx(opening, abs=1e-6)
    plane = (normal + 90) % 180
    assert min(abs((a - plane + 90) % 180 - 90) for a in info['crack_planes_deg']) < 1e-6


def test_picking_and_inversion_of_waveforms():
    t, ux, uy = synthetic(TRUTH, RECEIVERS)
    ur, ut = rotate(ux, uy, RECEIVERS)
    ap, as_ = pick(t, ur, ut, RECEIVERS)
    solution = invert(RECEIVERS, ap, as_)
    np.testing.assert_allclose(solution.m, TRUTH, rtol=0.03)


def test_common_delay_picking_is_not_biased_by_noise():
    gp, _ = operators(RECEIVERS)
    exact = gp @ TRUTH
    ratio = {'common': [], 'peak': []}
    for seed in range(30):
        t, ux, uy = synthetic(TRUTH, RECEIVERS, noise=0.05, rng=np.random.default_rng(seed))
        ur, ut = rotate(ux, uy, RECEIVERS)
        for method, values in ratio.items():
            ap, _ = pick(t, ur, ut, RECEIVERS, method=method)
            values.append(ap @ exact / (exact @ exact))
    assert np.mean(ratio['common']) == pytest.approx(1, abs=0.02)
    assert np.mean(ratio['peak']) > 1.04


def test_reads_the_simulator_text_format(tmp_path):
    source = np.array([750.0, 600.0])
    receivers = source + RECEIVERS
    t, ux, uy = synthetic(TRUTH, receivers, source=source)
    np.savetxt(tmp_path / 'UX_1.dat', np.column_stack([t, ux]))
    np.savetxt(tmp_path / 'Uy_1.dat', np.column_stack([t, uy]))
    np.savetxt(tmp_path / 'XY_1.dat', np.column_stack([receivers, receivers + 1]))
    t2, ux2, uy2, rec2 = read_simulation(tmp_path, 1)
    np.testing.assert_allclose(rec2, receivers)
    np.testing.assert_allclose(ux2, ux)
    import run_records
    solution = run_records.main([str(tmp_path), '1', '--source', '750', '600'])
    np.testing.assert_allclose(solution.m, TRUTH, rtol=0.03)
