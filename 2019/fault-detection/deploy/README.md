# Fault detection: runnable version

The 2019 work compared convolutional networks that pick faults on seismic images of the public F3
cube. This folder is a PyTorch rewrite of it that runs from a clean clone, on a CPU.

**It runs on synthetic data.** The F3 cube is not stored in the repository, so the numbers below say
nothing about F3 and cannot be compared with the 2019 results (fault-class F1 0.68).

[demo.ipynb](demo.ipynb) shows the whole pipeline with its figures.

## Run

```
pip install -r requirements.txt
python -m pytest tests
python run_metric_study.py
python run_comparison.py --train 1500
```

`run_comparison.py` trains four networks; this took about an hour on 4 CPU threads. With
`--evaluate-only` it reuses saved weights instead. The weights of the `Dense` network (21 MB) are
not committed, so that mode skips it.

## What is here

| Path | Content |
|---|---|
| `faultnet/generator.py` | layered velocity models with faults: the 2018-2019 `SeismicGenerator` class plus a random sampler |
| `faultnet/seismic.py` | new: synthetic sections by 1D convolution with a Ricker wavelet |
| `faultnet/models.py` | the architectures rewritten from Keras, and the autoencoder saved in 2019 with its original weights |
| `faultnet/metrics.py` | precision, recall, F1, Jaccard, SSIM, MSE |
| `run_metric_study.py` | how SSIM, F1 and MSE react to the dip of a predicted fault |
| `run_comparison.py` | training and comparison |

## Results on synthetics

200 test sections of 128x128; training on 1500 sections of 96x96, 12 epochs.

| model | parameters | precision | recall | F1 | Jaccard | SSIM |
|---|---|---|---|---|---|---|
| Dense | 5,346,464 | 0.36 | 0.31 | 0.31 | 0.19 | 0.75 |
| CNN | 38,210 | 0.76 | 0.91 | 0.83 | 0.71 | 0.92 |
| AE | 38,210 | 0.56 | 0.92 | 0.69 | 0.53 | 0.84 |
| AE multi-scale | 50,893 | 0.74 | 0.94 | 0.83 | 0.71 | 0.92 |
| AE 2019 weights | 29,122 | 0.38 | 0.53 | 0.43 | 0.29 | 0.69 |

![Predictions of the five models](results/comparison_examples.png)

- The multi-scale autoencoder and the plain CNN are level here; both are far ahead of the fully
  connected network.
- The 2019 weights were trained on F3 and applied to synthetics without retraining. They find the
  main faults and add many short false ones.
- `Dense` has 512 hidden units instead of 9216, so that it trains on a CPU.
- One training run with one random seed: small differences between models mean nothing.

![Precision-recall curves and F1 against SSIM](results/pr_and_f1_ssim.png)

## Choosing a metric

A single fault is the truth; the prediction is a constant false fault plus a line whose dip is
varied. F1 rises only near the true dip. SSIM also peaks where the line merges with the false fault:
a prediction with nothing right, only fewer false pixels, scores higher (0.51) than one with a line
5 degrees off the truth (0.49).

![Metrics against the dip of the predicted fault](results/metric_sensitivity.png)
