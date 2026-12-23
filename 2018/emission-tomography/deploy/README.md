# Emission tomography, runnable version

A Python (NumPy) version of the summation and of its weighting by source
mechanism, on synthetic records.

```
pip install -r requirements.txt
python run_demo.py
python -m pytest tests
```

`tomography.py` holds the surface array, travel times, the radiation pattern of a
double couple, the records and three ways of stacking.

## A shear source needs its polarities

Vertical strike slip 1.5 km below a star array of 192 receivers, 169 trial
points at the true depth, 432 trial mechanisms. Noise is relative to the largest
amplitude. Location error, m:

| method | noise 0.1 | noise 0.5 | noise 1.0 |
|---|---|---|---|
| amplitude stack | 100 | 100 | 100 |
| semblance | 100 | 100 | 100 |
| energy stack | 0 | 0 | 335 |
| stack weighted by the signs of a trial mechanism | 0 | 0 | 0 |

The radiation of a shear source changes sign across the array, so a plain sum
cancels exactly at the right place. Summing squares avoids that but accumulates
noise; searching over mechanisms keeps the coherent gain, at about ten times the
cost.

![images](results/images.png)

## Differences from the original

The 2018 code ran on field records with a C++/OpenMP kernel and travel times
from a velocity model; neither the data nor the model is included. Here the
rays are straight and the velocity constant. The C++ kernel was not rebuilt; it
is in [../unsorted](../unsorted).
