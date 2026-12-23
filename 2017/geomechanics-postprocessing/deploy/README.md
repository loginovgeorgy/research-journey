# Moment-tensor inversion: Python version

Which seismic moment tensor does a growing fracture look like? The 2017 work simulated fracture
growth numerically, recorded the elastic waves on a circle around the fracture tip and inverted the
P and S amplitudes for a 2D moment tensor `m = (M11, M22, M12)`. This folder is that processing,
rewritten from MATLAB.

**The records here are synthetic point-source waveforms.** The finite-difference wavefields of the
study are not in the repository, and the simulator is not part of this code.

[demo.ipynb](demo.ipynb) walks through the whole chain.

## Run

```
pip install -r requirements.txt
python -m pytest tests
python run_demo.py
python run_study.py
```

To invert records in the simulator's text format (`UX_n.dat`, `Uy_n.dat`, `XY_n.dat`):

```
python run_records.py FOLDER n --source X Y --aperture 90
```

The reader follows `unsorted/dat2mat.m`. It is tested on generated files of the same layout, not on
original simulator output.

## What is here

| Path | Content |
|---|---|
| `mtinv/operator.py` | far-field P and S amplitudes of a 2D point source |
| `mtinv/inversion.py` | least squares; fit to amplitudes of unknown polarity; joint estimate of the S velocity |
| `mtinv/source.py` | new: opening angle and possible crack planes from a tensor |
| `mtinv/records.py` | synthetic records, the simulator text format, amplitude picking |

## Results

Four sources, receivers on the upper half circle (the lower half is disturbed by waves running along
the fracture), noise 5% of the peak. Tensors are in units of 1e9 N m.

| scenario | true M11, M22, M12 | estimated | error | opening angle, deg | crack planes, deg |
|---|---|---|---|---|---|
| tensile opening | 3.23, 1.23, 0.00 | 3.23, 1.23, 0.00 | 0.2% | 90 | 90 |
| opening, rotated 22 deg | 2.95, 1.51, 0.69 | 2.96, 1.52, 0.70 | 0.4% | 90 | 112 |
| mixed, plane at 120 deg | 2.27, 0.28, 0.09 | 2.29, 0.30, 0.09 | 1.0% | 36 | 120 or 65 |
| shear along the fracture | 0.00, 0.00, -1.00 | 0.01, 0.02, -1.00 | 2.2% | 0 | 90 or 0 |

![Records and radiation patterns](results/scenarios.png)

The main fracture is at 90 degrees. In the second scenario the crack is turned by 22 degrees, as a
rotated stress field would do, and the tensor follows the crack, not the main fracture. A tensor with
a shear part fits two planes, so the fracture direction cannot be read from it alone.

![Condition number and error against aperture](results/aperture.png)

P amplitudes alone need a wide aperture. S amplitudes are about six times larger and make a narrow
aperture usable, but they do not see the isotropic part of the tensor.

These numbers describe the inversion under ideal conditions: the records are produced by the same
point-source formulas that are inverted. There is no near field, no scattering on the fracture walls
and no error in velocities or source position.

## Differences from the MATLAB code

- **Picking.** `get_max_amplitude.m` takes the largest absolute value in a window. With 5% noise that
  overestimates amplitudes by several percent. The default here takes one delay for the whole array
  and reads every trace at that moment; `method='peak'` gives the original behaviour.
- **Nonlinear inversion.** `smti_inversion_2017.m` calls a misfit function that reads `Model.K`,
  which the script never sets. It is replaced by `invert_magnitudes` and `invert_with_vs`.
