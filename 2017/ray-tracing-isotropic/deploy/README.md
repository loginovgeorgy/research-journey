# Ray tracing by bending, runnable version

A rewrite in Python (NumPy, SciPy) of the MATLAB code: rays are found by
Fermat's principle, adjusting the points where they cross the interfaces, and
the source is located by least squares with analytic derivatives.

```
pip install -r requirements.txt
python run_demo.py
python -m pytest tests
```

| file | contents |
|---|---|
| `raytrace/bending.py` | interfaces as planes, two-point rays with an analytic gradient (BFGS) |
| `raytrace/location.py` | source position and origin time from P and S times |

Checked against Snell's law, a direct search for one dipping interface,
reciprocity and finite differences.

## Location from one and two wells

Source 470 m deep, three layers, picks with 0.5 ms noise, origin time unknown.

| receivers | error in distance and depth, m | azimuth | 90% of linearised trials within, m |
|---|---|---|---|
| one vertical well | 1.0 | not determined | 4.0 |
| two vertical wells | 0.8 | error 0.05 deg | 2.2 |

![location](results/location.png)

With flat layers one vertical well gives distance and depth only: every point of
the dotted circle fits the times equally well. Azimuth has to come from
polarisations or from a second well.

## Limits

Only the first transmitted ray through the interfaces between source and
receiver is traced: no reflections and no head waves. Interfaces are planes and
must not cross within the area.

The anisotropic version of 2015 is
[here](../../../2015/anisotropic-ray-tracing/) and uses the same ray tracer.
The original code is in [../unsorted](../unsorted).
