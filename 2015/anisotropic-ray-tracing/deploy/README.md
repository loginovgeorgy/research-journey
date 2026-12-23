# Anisotropic ray tracing and inversion, runnable version

A rewrite in Python (NumPy, SciPy) of the MATLAB code. It uses the ray tracer of
[the isotropic study](../../../2017/ray-tracing-isotropic/deploy/) with
anisotropic layers.

```
pip install -r requirements.txt
python run_demo.py       # about 10 minutes
python -m pytest tests
```

| file | contents |
|---|---|
| `anisotropy/media.py` | Thomsen parameters, tilt, phase velocity; time and slowness of a segment |
| `anisotropy/inversion.py` | layer parameters from walkaway times, derivatives along fixed rays |

The time along a segment `r` is the largest `p . r` over the slowness surface,
and its gradient is the slowness `p` itself, so bending needs nothing else.
Tests compare with the Christoffel eigenvalues, the exact elliptical wavefronts
and Snell's law.

## Results

Three VTI layers, 9 shots and 11 receivers in a well, picks with 0.5 ms noise.

| wave | model fitted | RMS residual, ms |
|---|---|---|
| qP | isotropic | 6.05 |
| qP | anisotropic (vp0, epsilon, delta) | 0.46 |
| SH | isotropic | 9.29 |
| SH | anisotropic (vs0, gamma) | 0.48 |

The anisotropic fit reaches the noise level and returns the layer parameters
(table in [results/inversion.md](results/inversion.md)); delta of the deepest
layer, crossed by few rays, is the worst determined one.

Locating an event from two wells with each model:

| model | location error, m |
|---|---|
| anisotropic | 1.7 |
| isotropic | 71 |

![results](results/inversion.png)

## Limits

vs0 is taken as known when fitting qP. Only transmitted rays through plane
interfaces; for qSV with triplications the first arrival is used. The original
code is in [../unsorted](../unsorted).
