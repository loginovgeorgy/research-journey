# Bed boundaries from lateral sounding, runnable version

The study rebuilt in Python: synthetic lateral-sounding curves of thin-bedded
sections, a fully convolutional network that marks bed boundaries, and a
gradient baseline.

```
pip install -r requirements.txt
python run_experiments.py            # uses the saved weights
python run_experiments.py --retrain  # about two minutes on a CPU
python -m pytest tests
```

| file | contents |
|---|---|
| `welllog/forward.py` | potential of a point source in horizontal layers, five sondes |
| `welllog/data.py` | random thin-bedded sections and their logs |
| `welllog/detect.py` | four-layer network, gradient baseline, ROC area and boundary matching |

The forward solver is checked against the analytic two-layer solution and
reciprocity (see the tests).

## Results

Test section of 200 m with 174 boundaries, not used in training; thresholds
chosen on another section.

| method | ROC AUC per sample | boundaries found (within 0.2 m) | correct among picked | F1 |
|---|---|---|---|---|
| network | 0.985 | 98% | 97% | 0.97 |
| gradient of the curves | 0.912 | 89% | 92% | 0.90 |

Among the 33 boundaries of beds thinner than 0.5 m the network finds 94%, the
gradient method 88%.

![section](results/section.png)

## Differences from the paper

- The curves here are computed without a borehole and invasion zones, for
  isotropic beds. The paper used finite-element modelling with both, so its
  signals are harder; its figures (ROC area above 0.9 on synthetics, 0.89 on
  field data) are not comparable with the ones above.
- No field data.
- Filters are 31 samples long instead of 32.

The original notebooks are in [../unsorted](../unsorted).
