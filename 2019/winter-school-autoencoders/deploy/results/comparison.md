Synthetic test set: 200 sections 128x128. Training: 1500 sections 96x96, 12 epochs.

| model | parameters | precision | recall | F1 | Jaccard |
|---|---|---|---|---|---|
| autoencoder | 38,210 | 0.53 | 0.95 | 0.68 | 0.52 |
| variational autoencoder | 42,636 | 0.60 | 0.92 | 0.73 | 0.58 |

Spread of the VAE output over 16 latent samples (standard deviation of the fault probability):

- where the mean prediction is right: 0.015
- where it is wrong: 0.137
