# First-break picking, runnable version

The network of the 2019 abstract in PyTorch, two classic pickers and a check of
the picks through refraction statics and a stack, on a synthetic 2D line.

```
pip install -r requirements.txt
python run_experiments.py     # trains if there are no weights, then evaluates
python run_study.py           # network depth against training-set size, slow
python -m pytest tests
```

| file | contents |
|---|---|
| `fbpick/synthetic.py` | shot gathers: direct and head waves, statics, reflections, ground roll, noise |
| `fbpick/pickers.py` | CNN (three classes per sample), STA/LTA, modified energy ratio |
| `fbpick/statics.py` | surface-consistent statics from the picks, NMO stack |

## Results

Test line of 2383 traces ([results/picking.md](results/picking.md)):

| picker | within 3 samples | mean error, samples | statics error, ms |
|---|---|---|---|
| CNN | 99.9% | 0.3 | 0.2 |
| STA/LTA | 98.7% | 2.2 | 0.2 |
| modified energy ratio | 92.3% | 20.6 | 0.3 |

![gathers](results/gathers.png)

Within 3 samples against the noise level (training saw 0.01-0.12):

| picker | 0.03 | 0.1 | 0.2 | 0.3 |
|---|---|---|---|---|
| CNN | 99.9% | 99.9% | 99.5% | 92.4% |
| STA/LTA | 98.7% | 98.7% | 91.2% | 69.1% |
| modified energy ratio | 92.2% | 92.0% | 84.8% | 64.6% |

At low noise a well-tuned classic picker is nearly as good as the network, and
all three give statics that stack equally well. The network pays off in noise.

![stacks](results/stacks.png)

Depth of the network against the size of the training set, as in the abstract
(within 3 samples, 500 training steps in every case):

| hidden layers | 1000 traces | 5000 traces | 20000 traces |
|---|---|---|---|
| 1 | 84.3% | 89.3% | 90.2% |
| 2 | 86.3% | 94.2% | 94.7% |
| 3 | 92.0% | 96.7% | 96.6% |
| 4 | 93.7% | 97.4% | 97.0% |
| 5 | 95.1% | 97.9% | 98.1% |

Depth helps throughout; beyond 5000 traces more data changes little at this
number of steps.

## Differences from the 2019 work

The abstract reports 95% of picks within 3 samples on 4.5 million real traces.
Those data are not included, and synthetic first arrivals are much simpler, so
the numbers here are not comparable with that figure. The original notebooks are
in [../unsorted](../unsorted).
