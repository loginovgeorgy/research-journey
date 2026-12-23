# Weak-event detection, runnable version

A rewrite in Python (NumPy, SciPy, PyTorch) of the work on detecting weak local
earthquakes in noisy three-component records (Dergach, Loginov, Yaskevich,
Ulianov, Pyataev, Geomodel 2021), together with the classic STA/LTA and MER
detectors of the 2018 notebooks.

```
pip install -r requirements.txt
python run_experiments.py            # uses the saved weights
python run_experiments.py --retrain  # trains the network again, a few minutes on a CPU
python -m pytest tests
```

| file | contents |
|---|---|
| `weak/synthetic.py` | P and S arrivals on three components, noise with hum, spikes, bursts and machinery impacts |
| `weak/detectors.py` | preprocessing (band-pass 10-80 Hz, 100 s running normalisation), STA/LTA, MER, the network, triggering and scoring |

## Results on synthetic records

One hour with 120 events. Every detector gets its threshold and shortest trigger
chosen on a separate record of the same kind.

| noise | detector | events detected | false triggers per hour |
|---|---|---|---|
| background, hum, bursts | CNN | 94.2% | 13 |
| background, hum, bursts | STA/LTA | 95.8% | 28 |
| background, hum, bursts | MER | 87.5% | 31 |
| the same plus 2 impacts a minute | CNN | 86.7% | 28 |
| the same plus 2 impacts a minute | STA/LTA | 55.0% | 46 |
| the same plus 2 impacts a minute | MER | 63.3% | 36 |

![curves](results/detection_curves.png)

An impact is a single arrival shaped like a seismic wave, without a P-S pair.
Energy ratios cannot tell it from an event; the network sees several seconds at
once and rejects many of them.

![one minute of the record](results/record.png)

## Limits

- The data are synthetic. The 2021 abstract tested on three days of records of
  a local network and reports no false triggers for the network against 31 for
  MER; that result is not reproduced here.
- The network here is smaller than the one of the abstract and still raises
  false triggers on impacts.
- A trigger longer than 10 s counts as false, otherwise one trigger over the
  whole record would "find" every event.

The original notebooks and code are in [../unsorted](../unsorted).
