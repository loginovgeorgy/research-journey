# Structure-tensor partial stack, runnable version

A Python (NumPy, SciPy) version of the method of the 2016 abstract on synthetic
patches.

```
pip install -r requirements.txt
python run_demo.py        # a few minutes, mostly the semblance scan
python -m pytest tests
```

`stensor.py`: the tensor, slownesses from its main eigenvector, the plane-wave
stack and a semblance scan over a grid of slownesses for comparison.

## Results

7 x 7 receivers 8 m apart, random arrival directions, noise relative to the
signal peak. Median slowness error, ms/km (stack peak over noise in brackets):

| case | gradient averaged first (2016) | outer products averaged | semblance scan |
|---|---|---|---|
| random noise 0.3 | 12 (62) | 9 (62) | 8 (51) |
| random noise 0.6 | 18 (31) | 28 (30) | 8 (26) |
| random noise 1.0 | 29 (19) | 18300 (2) | 8 (16) |
| noise 0.3 and ground roll | 16 (64) | 35 (63) | 9 (64) |
| time per patch | 0.035 s | 0.042 s | 13 s |

One trace alone has a ratio of 2.7 to 9 in these cases.

The choice made in 2016, to average the gradient over the patch before forming
the tensor, matters: it removes noise before the products, while the usual
textbook average of outer products breaks down at noise 1.0. The scan is more
accurate in slowness (its error here is set by the grid step) and costs hundreds
of times more in this implementation; the stacks are of similar quality.

![patch](results/patch.png)

## Limits

Synthetic plane waves and one event per record; the real data of the abstract
are not included. Averaging the gradient first assumes a moveout across the
patch that is small compared with the period.

The original code is in [../unsorted](../unsorted).
