# Signal and filtering explorer, runnable version

The MATLAB GUI of 2014 rewritten with Matplotlib widgets.

```
pip install -r requirements.txt
python app.py
python -m pytest tests
```

Choose a wavelet and a filter, move the sliders, and see the trace and its
spectrum before and after filtering. `signals.py` holds the wavelets and the
zero-phase trapezoidal filters and can be used on its own.

![window](results/window.png)

The original code is in [../unsorted](../unsorted).
