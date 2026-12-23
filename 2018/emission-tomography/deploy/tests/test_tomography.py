import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import tomography as tm

RECEIVERS = tm.surface_array(6, 10)
SOURCE = np.array([100.0, 50.0, 1200.0])
DT = 0.002


def test_double_couple_has_no_volume_change():
    m = tm.double_couple(35, 65, -20)
    assert abs(np.trace(m)) < 1e-12
    np.testing.assert_allclose(np.sort(np.linalg.eigvalsh(m)), [-1, 0, 1], atol=1e-12)


def test_isotropic_source_is_found_by_a_plain_stack():
    u = tm.record(SOURCE, np.eye(3), RECEIVERS, DT)
    sources = tm.grid([0, 100, 200], [-50, 50, 150], [1100, 1200, 1300])
    image, _ = tm.locate(u, sources, RECEIVERS, DT, 'amplitude')
    np.testing.assert_allclose(sources[image.argmax()], SOURCE)


def test_stack_of_one_point_matches_a_direct_sum():
    u = tm.record(SOURCE, np.eye(3), RECEIVERS, DT, noise=0.1)
    times = tm.travel_times(SOURCE[None], RECEIVERS)
    shift = np.rint((times[0] - times[0].min()) / DT).astype(int)
    expected = np.mean([np.pad(tr, (0, shift.max() + 1))[s:s + u.shape[1]]
                        for tr, s in zip(u, shift)], axis=0)
    np.testing.assert_allclose(tm.stack(u, times, DT)[0], expected)


def test_signs_of_the_true_mechanism_restore_the_stack():
    moment = tm.double_couple(35, 90, 0)
    u = tm.record(SOURCE, moment, RECEIVERS, DT)
    times = tm.travel_times(SOURCE[None], RECEIVERS)
    signs = np.sign(tm.radiation(SOURCE[None], RECEIVERS, moment))
    plain = np.abs(tm.stack(u, times, DT)).max()
    weighted = np.abs(tm.stack(u, times, DT, weights=signs)).max()
    assert weighted > 2 * plain


def test_mechanism_search_matches_the_weighted_stack():
    moment = tm.double_couple(30, 90, 0)
    u = tm.record(SOURCE, moment, RECEIVERS, DT, noise=0.1)
    trial = [(30, 90, 0), (120, 60, 90)]
    values, which = tm.mechanism_search(u, SOURCE[None], RECEIVERS, DT, trial)
    times = tm.travel_times(SOURCE[None], RECEIVERS)
    signs = np.sign(tm.radiation(SOURCE[None], RECEIVERS, tm.double_couple(*trial[which[0]])))
    assert which[0] == 0
    assert values[0] == np.abs(tm.stack(u, times, DT, weights=signs)).max()


def test_semblance_is_between_zero_and_one():
    u = tm.record(SOURCE, np.eye(3), RECEIVERS, DT, noise=0.3)
    s = tm.stack(u, tm.travel_times(SOURCE[None], RECEIVERS), DT, mode='semblance')
    assert s.min() >= 0 and s.max() <= 1 + 1e-9
