Share of onsets found within 3 samples. Training: 20000 traces with noise 0.01-0.2 of the peak; 0.35 and higher was never seen.

| network | parameters | noise 0.05 | noise 0.1 | noise 0.2 | noise 0.35 | noise 0.5 | noise 0.7 |
|---|---|---|---|---|---|---|---|
| dense | 33,024 | 100.0% | 100.0% | 96.4% | 65.5% | 39.4% | 25.8% |
| convolution + dense | 415,008 | 100.0% | 100.0% | 95.2% | 56.4% | 30.9% | 18.8% |
| LSTM | 30,336 | 100.0% | 100.0% | 98.7% | 41.5% | 11.6% | 10.7% |
