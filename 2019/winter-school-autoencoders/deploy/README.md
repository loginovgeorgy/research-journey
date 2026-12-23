# Autoencoder and VAE for fault segmentation, runnable version

The variational autoencoder of the winter-school notebooks, rewritten in PyTorch
and compared with a plain autoencoder. Data, the plain autoencoder and the
metrics are those of the [fault-detection study](../../fault-detection/deploy/).

```
pip install -r requirements.txt
python vae.py             # trains both, about an hour on a CPU
python -m pytest tests
```

## A bug in the original

`EAGE_conv_vae.ipynb` applied one and the same convolution to get both the mean
and the variance of the latent map, so the two were always equal. Here they are
separate layers, and the KL term uses the same definition of the variance as the
sampling.

## Results

Synthetic sections; 1500 for training, 200 for testing, one run of each model.

| model | precision | recall | F1 | Jaccard |
|---|---|---|---|---|
| autoencoder | 0.53 | 0.95 | 0.68 | 0.52 |
| variational autoencoder | 0.60 | 0.92 | 0.73 | 0.58 |

With a single run the difference between the two should not be over-read. What
the VAE adds is a spread over latent samples, which is about nine times larger
where the prediction is wrong (0.137) than where it is right (0.015), so it can
point at the places to check. It is also high along the edges of correctly found
faults.

![examples](results/vae_examples.png)

The original notebooks are in [../unsorted](../unsorted).
