# Parallel implementation of a microseismic data processing algorithm (MNSK-2013)

G. Loginov, N. Dozmorov, A. Khoroshev, A. Kurchanov. Scientific adviser: A. A. Duchkov.
International Students' Scientific Conference (MNSK), Novosibirsk, 2013.

[Slides (PPTX, English translation)](MNSK-2013_Loginov_slides_EN.pptx) | [original in Russian](MNSK-2013_Loginov_slides.pptx)

## Problem

Locating microseismic events with a surface array by coherent summation (emission tomography):
about 2500 receivers, 24 hours of recording at 1 ms sampling (around 500 GB),
and a scanning grid of 300 x 300 x 300 nodes.

## Approach

- Data are split between cluster nodes (MPI).
- Image computation for different grid points is split between the cores of a node, using Intel MKL.
- Tests on the Siberian Supercomputer Center cluster showed close to linear speed-up.

The original source code of this work has not survived in the archive.
A later C++ summation kernel for the same method is in [2018/emission-tomography](../../2018/emission-tomography/).

## Figures (synthetic data)

![Synthetic gather with noise](figures/synthetic-gather.png)

![Filtering and detection parameter](figures/filtering-and-detection.png)

![Source wavelet](figures/source-wavelet.png)
