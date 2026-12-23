Test line: 2383 traces with its own near-surface model and noise.

| picker | within 1 sample | within 3 samples | mean error, samples | statics error, ms | stack power vs true statics |
|---|---|---|---|---|---|
| CNN | 98.7% | 99.9% | 0.3 | 0.2 | 1.00 |
| STA/LTA | 98.4% | 98.7% | 2.2 | 0.2 | 1.00 |
| modified energy ratio | 50.9% | 92.3% | 20.6 | 0.3 | 1.00 |
| no statics | - | - | - | 8.2 | 0.52 |

Share of picks within 3 samples against the noise level (relative to the first arrival). Training saw 0.01-0.12.

| picker | noise 0.03 | noise 0.1 | noise 0.2 | noise 0.3 |
|---|---|---|---|---|
| CNN | 99.9% | 99.9% | 99.5% | 92.4% |
| STA/LTA | 98.7% | 98.7% | 91.2% | 69.1% |
| modified energy ratio | 92.2% | 92.0% | 84.8% | 64.6% |
