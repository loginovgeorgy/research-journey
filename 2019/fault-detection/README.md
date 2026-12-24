# Fault detection on seismic images (2018-2019)

Convolutional networks that pick geological faults on seismic sections of the public F3
(Netherlands) cube, presented at the EAGE Annual Conference, London, 2019 (A. Lapteva, first author).

Four U-Net variants were compared. The one preferred on visual inspection, because it kept faults
narrow and also marked unlabelled ones, had precision 0.55, recall 0.87 and F1 0.68 on the fault class;
another variant scored higher (F1 0.75). The abstract also gives a Jaccard score of 0.94 for the preferred
model. That figure is not for the fault class alone: F1 0.68 corresponds to a fault-class Jaccard of about 0.52.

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

## Related publications

- A. Lapteva, G. Loginov, A. Duchkov, S. Alyamkin. The comparison of convolution neural networks for localized capturing detection of faults on seismic images. EAGE, London, 2019.
