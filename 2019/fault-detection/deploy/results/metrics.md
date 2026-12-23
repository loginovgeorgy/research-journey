| model | parameters | precision | recall | F1 | Jaccard | SSIM |
|---|---|---|---|---|---|---|
| Dense | 5,346,464 | 0.36 | 0.31 | 0.31 | 0.19 | 0.75 |
| CNN | 38,210 | 0.76 | 0.91 | 0.83 | 0.71 | 0.92 |
| AE | 38,210 | 0.56 | 0.92 | 0.69 | 0.53 | 0.84 |
| AE multi-scale | 50,893 | 0.74 | 0.94 | 0.83 | 0.71 | 0.92 |
| AE 2019 weights | 29,122 | 0.38 | 0.53 | 0.43 | 0.29 | 0.69 |

Synthetic test set: 200 sections 128x128. Training: 1500 sections 96x96, 12 epochs, seed 0. The 2019 weights were trained on F3 and are not retrained.
