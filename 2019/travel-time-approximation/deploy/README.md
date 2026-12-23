# Travel-time approximation, runnable version

A rewrite in Python (NumPy, PyTorch) of the study presented at EAGE 2019
(Grubas, Loginov, Duchkov): compute eikonal travel times on a coarse grid of
sources, fit a network with one hidden layer, and use it in place of the large
travel-time table when locating a seismic event.

```
pip install -r requirements.txt
python run_experiments.py   # two models, location of an event (about 6 minutes on a CPU)
python run_study.py         # neurons, activations, inputs
python -m pytest tests
```

`demo.ipynb` goes through the steps on a small case.

| file | contents |
|---|---|
| `ttnn/eikonal.py` | first-order fast sweeping solver for many sources at once |
| `ttnn/models.py` | two synthetic velocity models, 201 x 201 nodes with a 10 m step |
| `ttnn/tables.py` | travel-time tables, computed from the receivers by reciprocity |
| `ttnn/network.py` | input features and the one-layer network (L-BFGS, log-cosh loss) |
| `ttnn/imaging.py` | synthetic records and location by stacking along travel-time curves |

## Results

![velocity, times, error](results/approximation.png)

| model | inputs | hidden neurons | coarse grid, share of sources | mean error, ms | best constant velocity, ms |
|---|---|---|---|---|---|
| 1D, thin layers | R, Z | 4 | 1.1% | 2.40 | 34.66 |
| 2D, curved layers and a lens | R, Z, X, A | 100 | 4.2% | 2.99 | 42.49 |

R is the source-receiver distance, Z the source depth, X the source position,
A the azimuth of the ray. The table has about 32 MB; the networks have 0.1 and
2.4 kB of weights.

![location](results/location.png)

Error of the located event, m (grid step of the search 20 m):

| model | eikonal table | network | constant velocity |
|---|---|---|---|
| 1D | 22 | 22 | 10 |
| 2D | 22 | 50 | 404 |

In the 2D model the network keeps the event close to its place, while a
constant velocity misses by 400 m. In the 1D model the velocity changes almost
only with depth and gradually on average, and a single effective velocity is
already enough to locate this event.

![neurons](results/neurons.png)

Numbers for this figure and for the choice of inputs are in
[results/study.md](results/study.md).

## Differences from the abstract

- The velocity models are new synthetic ones, so the numbers are not comparable
  one to one. The abstract reports 1 ms (1D, 4 neurons) and 2.7 ms (2D, 100
  neurons); here the figures are 2.4 and 3.0 ms.
- The reference times come from the first-order solver in this folder. It has
  its own error of a few milliseconds against the exact solution on a 10 m grid,
  which is not included in the numbers above.
- Speed-up over computing the table was not measured here.

The original notebooks are in [../unsorted](../unsorted).
