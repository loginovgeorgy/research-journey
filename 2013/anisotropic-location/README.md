# Downhole microseismic location in anisotropic media (2013)

G. Loginov (speaker), S. V. Yaskevich, A. A. Duchkov. Conference talk, Novosibirsk, 2013.

[Slides (PPTX, English translation)](slides_EN.pptx). One report page with field data was replaced by a placeholder; window titles in two software screenshots were painted over.

## Problem

Locating hydraulic-fracturing microseismic events recorded by a borehole array, when the medium
is transversely isotropic with a vertical symmetry axis (VTI).

## Approach

- A modified processing workflow: events are located while the anisotropic velocity model is refined.
- Inverse kinematic problem for event coordinates and Thomsen parameters, with anisotropic ray tracing.
- Accuracy of the event azimuth and location estimated on synthetic tests with noisy polarisations.

The ray-tracing code that grew out of this work is in
[2015/anisotropic-ray-tracing](../../2015/anisotropic-ray-tracing/).

## Figures

![Group velocity surfaces](figures/group-velocities.jpg)

![Synthetic location test](figures/synthetic-location-test.jpg)
