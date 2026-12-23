import sys
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import app
import signals

T = app.T


def test_wavelets_are_centred_where_asked():
    assert T[np.argmax(signals.ricker(T, 1, 30, 0.2))] == pytest.approx(0.2)
    b = signals.berlage(T, 2.0, 30, 0.18, 1500)
    assert not b[T <= 0.18].any() and np.abs(b).max() == pytest.approx(2.0)


def test_filters_pass_and_stop():
    low, high = np.sin(2 * np.pi * 10 * T), np.sin(2 * np.pi * 100 * T)
    middle = slice(100, 400)
    for kind, corners, kept in (('low', [30, 50], low), ('high', [50, 70], high),
                                ('band', [60, 80, 130, 150], high)):
        out = signals.apply(low + high, app.DT, kind, corners)
        np.testing.assert_allclose(out[middle], kept[middle], atol=0.1)
    with pytest.raises(ValueError):
        signals.response(T, 'notch', [1, 2])


def test_window_reacts_to_its_controls():
    window = app.App(plt)
    first = window.filtered.copy()
    window.f.set_val(80)
    assert not np.allclose(window.filtered, first)
    for name in app.WAVELETS:
        window.wavelet.set_active(list(app.WAVELETS).index(name))
        assert np.isfinite(window.filtered).all()
    window.kind.set_active(1)
    assert window.corners()[0] == 'low'
    plt.close('all')
