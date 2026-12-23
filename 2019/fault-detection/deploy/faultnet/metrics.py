"""Metrics discussed in the 2019 draft: precision, recall, F1, Jaccard, SSIM, MSE."""
import numpy as np
from skimage.metrics import structural_similarity


def scores(truth, pred):
    truth, pred = truth.astype(bool), pred.astype(bool)
    tp = np.sum(truth & pred)
    fp = np.sum(~truth & pred)
    fn = np.sum(truth & ~pred)
    precision = tp / (tp + fp) if tp + fp else 0.0
    recall = tp / (tp + fn) if tp + fn else 0.0
    f1 = 2 * tp / (2 * tp + fp + fn) if tp + fp + fn else 1.0
    jaccard = tp / (tp + fp + fn) if tp + fp + fn else 1.0
    return {'precision': float(precision), 'recall': float(recall),
            'f1': float(f1), 'jaccard': float(jaccard)}


def ssim(a, b):
    """SSIM of the masks times SSIM of their complements, as in the 2019 notebook."""
    a, b = a.astype(float), b.astype(float)
    return float(structural_similarity(a, b, data_range=1.0)
                 * structural_similarity(1 - a, 1 - b, data_range=1.0))


def mse(a, b):
    return float(np.mean((a.astype(float) - b.astype(float)) ** 2))
