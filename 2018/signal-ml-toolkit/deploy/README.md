# Signal and image helpers, runnable version

```
pip install -r requirements.txt
python demo.py
python -m pytest tests
```

| file | contents | original |
|---|---|---|
| `sigml/process.py` | trapezoidal band-pass, normalisation, RMS gain control, patch sampling | `process.py` |
| `sigml/picking.py` | picks from network probabilities (maximum, threshold, steepest rise), error measures | `predict.py` |
| `sigml/losses.py` | class-weighted cross-entropy, now in PyTorch | `losses.py` |

![processing](results/processing.png)

The demo uses a synthetic section; the "network output" in it is a smoothed
energy, only to show the picking functions at work.

Fixed on the way: the original `process.py` calls functions under names that do
not exist (`forward_fourier`, `backward_fourier`), and `predict.py` uses a
module `ut` it never imports. The model builders and plotting helpers were not
ported; they are in [../unsorted](../unsorted).
