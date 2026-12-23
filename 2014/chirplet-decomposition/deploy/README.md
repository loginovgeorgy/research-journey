# Chirplet decomposition, runnable version

A Python (NumPy, SciPy) version: matching pursuit with seven-parameter
asymmetric Gaussian chirplets, each fitted by least squares, followed by a joint
refinement of all atoms.

```
pip install -r requirements.txt
python chirplet.py
python -m pytest tests
```

![decomposition](results/decomposition.png)

On three overlapping atoms in noise (5% of the strongest) the sum of the atoms
follows the clean signal with an RMS error of 0.013. Amplitude, time, frequency
and decay come out close to the truth; asymmetry, chirp rate and phase trade off
against each other and are poorly determined at this noise level
([table](results/atoms.md)). A single noise-free atom is recovered exactly (see
the tests).

The original code is in [../unsorted](../unsorted).
