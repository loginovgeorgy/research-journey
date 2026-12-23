Test section: 200 m, 174 boundaries, not used in training. Thresholds chosen on another section.

| method | ROC AUC per sample | boundaries found (within 0.2 m) | correct among picked | F1 |
|---|---|---|---|---|
| CNN | 0.985 | 98% | 97% | 0.97 |
| gradient of the curves | 0.912 | 89% | 92% | 0.90 |

Boundaries of beds thinner than 0.5 m (33):

- CNN: 94% found
- gradient of the curves: 88% found
