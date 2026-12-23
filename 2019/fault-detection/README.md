# Fault detection on seismic images (2018-2019)

Convolutional networks that pick geological faults on seismic sections of the public F3
(Netherlands) cube. Presented at the EAGE Annual Conference, London, 2019: the best model reached
F1 0.68 on the fault class and Jaccard 0.94.

| Folder | Content |
|---|---|
| [deploy/](deploy/) | a PyTorch rewrite that runs today, on synthetic data: package, tests, demo notebook, results |
| [unsorted/](unsorted/) | the original notebooks and scripts, as written |
| [figures/](figures/) | plots saved in the original notebooks |

## Original code

| File | What it does |
|---|---|
| `unsorted/start/sgen.py`, `Generator*.ipynb` | generator of faulted velocity models |
| `unsorted/start/processing*.ipynb` | stacking of modelled shot gathers into sections |
| `unsorted/start/image_model.py`, `check_images.ipynb` | loading and checking the generated models |
| `unsorted/F3_project.ipynb` | preparing fault and horizon labels on F3 |
| `unsorted/prediction/` | applying the trained network to the F3 cube and writing SEG-Y |

The originals expect data files that are not in the repository and local paths that were replaced
with placeholders, so they are for reading, not for running.
