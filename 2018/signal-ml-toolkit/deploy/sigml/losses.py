"""Class-weighted losses (``src/utils/losses.py``) in PyTorch."""
import torch
from torch import nn


def weighted_categorical_crossentropy(weights):
    """Cross-entropy on logits (batch, classes, ...) with a weight per class."""
    return nn.CrossEntropyLoss(weight=torch.as_tensor(weights, dtype=torch.float32))


def weighted_binary_crossentropy(zero_weight):
    """Binary cross-entropy on probabilities; the ones get ``1 - zero_weight``."""
    def loss(predicted, target):
        weight = target * (1 - zero_weight) + (1 - target) * zero_weight
        return nn.functional.binary_cross_entropy(predicted, target, weight=weight)
    return loss
