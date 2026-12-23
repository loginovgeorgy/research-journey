Mean absolute error, ms, against the number of neurons.

### 1D thin layers

| activation | 2 | 4 | 8 | 16 | 32 | 64 |
|---|---|---|---|---|---|---|
| tanh | 3.63 | 2.14 | 1.48 | 1.27 | 1.23 | 1.20 |
| relu | 6.75 | 2.98 | 2.18 | 1.45 | 1.07 | 0.92 |
| sigmoid | 3.61 | 2.49 | 1.70 | 1.49 | 1.49 | 1.20 |

### 2D inhomogeneous

| activation | 2 | 4 | 8 | 16 | 32 | 64 |
|---|---|---|---|---|---|---|
| tanh | 10.11 | 7.88 | 5.29 | 3.99 | 3.81 | 3.39 |
| relu | 11.32 | 7.63 | 6.29 | 4.19 | 3.08 | 2.42 |
| sigmoid | 9.31 | 6.52 | 5.11 | 4.08 | 4.12 | 3.89 |

| inputs, 32 tanh neurons | mean error, ms |
|---|---|
| R, Z | 17.70 |
| R, Z, X | 8.34 |
| R, Z, X, A | 3.81 |
