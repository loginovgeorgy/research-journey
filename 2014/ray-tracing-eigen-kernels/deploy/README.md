# Christoffel kernels, runnable version

Phase velocities, polarisations and ray (group) velocities for a grid of wave
normals, for the stiffness matrix used in the 2014 code.

```
pip install -r requirements.txt
python christoffel.py        # timings and a figure
python -m pytest tests
```

| solver | time for 160 000 directions, s | largest relative error |
|---|---|---|
| one LAPACK call per direction | 8.10 | reference |
| one batched call | 0.79 | 0 |
| closed form (roots of the cubic) | 0.80 | 2e-13 |

Batching the calls gives the factor of ten. A closed-form solution in NumPy is
no faster than batched LAPACK and needs care where two eigenvalues are close.
(Timings from one laptop CPU.)

![velocities](results/velocities.png)

The C++ sources in [../unsorted](../unsorted) need Intel IPP and MKL and were
not rebuilt for this version. Two things differ on purpose: waves are ordered
by velocity here (the original told the shear waves apart by a polarisation
component), and the original indexes its direction grid with the wrong stride,
which is harmless only while both angle counts are equal.
