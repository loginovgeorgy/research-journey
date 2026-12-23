# VTI velocities and wavefield separation, runnable version

A Python (NumPy) version of the two studies.

```
pip install -r requirements.txt
python run_demo.py
python -m pytest tests
```

| file | contents |
|---|---|
| `vti.py` | exact phase and ray velocities, polarizations; Thomsen's approximation; effective velocity |
| `separation.py` | rotation of a three-component record to its principal axes |

## Thomsen's approximation against the exact solution

An isotropic medium (vp 5000, vs 2000 m/s) with C44 reduced and C11, C66
increased by the same share. Largest error of the ray speed, m/s:

| change | epsilon | qP | qSV | SH |
|---|---|---|---|---|
| 2% | 0.01 | 1 | 3 | 0 |
| 5% | 0.025 | 4 | 34 | 3 |
| 10% | 0.05 | 15 | 65 | 11 |
| 20% | 0.10 | 48 | 481 | 45 |

qSV is the first to fail: its anisotropy is governed by
(vp/vs)^2 (epsilon - delta), which is 1.3 in the last row, far from small, and
the true wavefront folds into a triplication that the formula cannot follow.

![results](results/anisotropy.png)

## Three-component separation

On a synthetic record with orthogonally polarized P and S waves, rotation to the
principal axes of the covariance matrix puts each wave on its own component.
The 2015 script multiplied by the transposed matrix, which separates them only
partly (share of energy on one component: 0.87 for P, 0.66 for S, against 1.00).

The full table is in [results/results.md](results/results.md). The chirplet
envelopes used in the original study are covered by
[chirplet-decomposition](../../../2014/chirplet-decomposition/). The original
code is in [../unsorted](../unsorted).
