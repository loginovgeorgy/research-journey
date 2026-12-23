# First networks for onset picking, runnable version

The 2018 exercise rewritten in PyTorch: three small networks that take a trace
of 128 samples and return the sample where the wavelet starts.

```
pip install -r requirements.txt
python first_steps.py     # trains all three, a few minutes on a CPU
python -m pytest tests
```

Share of onsets found within 3 samples (training noise 0.01-0.2 of the peak):

| network | parameters | noise 0.05 | noise 0.1 | noise 0.2 | noise 0.35 | noise 0.5 | noise 0.7 |
|---|---|---|---|---|---|---|---|
| dense | 33,024 | 100.0% | 100.0% | 96.4% | 65.5% | 39.4% | 25.8% |
| convolution + dense | 415,008 | 100.0% | 100.0% | 95.2% | 56.4% | 30.9% | 18.8% |
| LSTM | 30,336 | 100.0% | 100.0% | 98.7% | 41.5% | 11.6% | 10.7% |

![picking](results/picking.png)

All three solve the task inside the range of noise they saw. Outside it they
degrade quickly, the recurrent one fastest: the training set, not the
architecture, sets the limit. The convolutional variant with a dense head has
ten times more parameters and gains nothing; a fully convolutional network, as
in the [first-break work of 2019](../../../2019/first-break-picking/), is the
better way to use convolutions here.
