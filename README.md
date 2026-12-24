# Research and engineering journey, 2013-2026

Georgy N. Loginov: from microseismic monitoring to industrial machine learning.

[Full list of publications](PUBLICATIONS.md).

Student field camps: [Khakassia, 2013](2013/field-camp-shira/) and [Altai, 2015](2015/field-camp-altai/).

Each year folder lists the published results, the conference talks (in English) and, where it can be shared,
the research code of that time. Talks originally given in Russian were translated; hidden backup slides,
company names and client field names were removed. Some illustrations on the slides come from other
publications and belong to their authors.
Each code topic has two parts:

- `unsorted/` - the code of that time, kept as written. Data sets and third-party files are not
  included, notebooks keep their figures but mostly not their text outputs, and plots of non-public
  field data are left out, so most of these scripts will not run end to end.
- `deploy/` - a rewrite made in 2026 that does run, with tests and a README. It uses synthetic data
  unless it says otherwise, so its numbers are not those of the publications; each README states
  what differs.

## Where to start

Four of the runnable rewrites (synthetic data):

<table>
<tr>
<td width="50%" valign="top"><a href="2019/first-break-picking/deploy/"><b>First-break picking (2019)</b><br><img src="2019/first-break-picking/deploy/results/gathers.png" alt="First-break picking (2019)"></a><br>A convolutional network against two classic pickers, checked through statics and a stack.</td>
<td width="50%" valign="top"><a href="2019/fault-detection/deploy/"><b>Fault detection (2019)</b><br><img src="2019/fault-detection/deploy/results/pr_and_f1_ssim.png" alt="Fault detection (2019)"></a><br>Several networks compared on faulted sections, and how far to trust each metric.</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="2019/travel-time-approximation/deploy/"><b>Travel-time approximation (2019)</b><br><img src="2019/travel-time-approximation/deploy/results/approximation.png" alt="Travel-time approximation (2019)"></a><br>Small networks in place of large travel-time tables.</td>
<td width="50%" valign="top"><a href="2017/geomechanics-postprocessing/deploy/"><b>Seismic emission of fracturing (2017)</b><br><img src="2017/geomechanics-postprocessing/deploy/results/scenarios.png" alt="Seismic emission of fracturing (2017)"></a><br>Moment-tensor inversion for different fracture-growth mechanisms.</td>
</tr>
</table>

## Years

| Year | Theme | Talks | Code |
|---|---|---|---|
| [2013](2013/) | Microseismic monitoring: first results | [3](2013/#talks) | - |
| [2014](2014/) | Processing software and anisotropic ray tracing | [5](2014/#talks) | signal-filtering-gui, ray-tracing-eigen-kernels, chirplet-decomposition |
| [2015](2015/) | Joint surface and downhole monitoring | [3](2015/#talks) | anisotropic-ray-tracing, anisotropy-studies |
| [2016](2016/) | Structure tensor and moment tensor resolvability | [5](2016/#talks) | structure-tensor |
| [2017](2017/) | Geomechanics and source mechanisms | [1](2017/#talks) | ray-tracing-isotropic, geomechanics-postprocessing |
| [2018](2018/) | Moving to machine learning | [2](2018/#talks) | emission-tomography, ml-first-steps, signal-ml-toolkit, weak-event-detection |
| [2019](2019/) | Deep learning on seismic and well data | [3](2019/#talks) | first-break-picking, travel-time-approximation, fault-detection, winter-school-autoencoders, well-log-cnn |
| [2020](2020/) | Neural surrogates for physics | - | - |
| [2021](2021/) | Physics-constrained learning | - | - |
| [2022](2022/) | Neural Eikonal Solver | - | - |
| [2024](2024/) | Industrial-scale interpretation | - | - |
| [2025](2025/) | Scaling up | - | - |
| [2026](2026/) | Vision Transformers in the interpretation workflow | - | - |
