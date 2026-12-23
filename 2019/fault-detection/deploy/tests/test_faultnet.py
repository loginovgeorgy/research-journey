import numpy as np
import torch

from faultnet import models
from faultnet.generator import SeismicGenerator, random_model
from faultnet.metrics import scores
from faultnet.seismic import make_dataset
from run_metric_study import sweep

LAYER = {'type': 'layer', 'depth': 32, 'velocity': 3000, 'n_periods': 1.0,
         'start_part': 0.0, 'wave_h': 0}


def test_flat_layer_without_faults():
    velocity, faults = SeismicGenerator((64, 64)).get_image([LAYER])
    assert velocity.shape == faults.shape == (64, 64)
    assert faults.sum() == 0
    assert (velocity[:33] == 2000).all() and (velocity[33:] == 3000).all()


def test_fault_displaces_layer_and_is_labelled():
    fault = {'type': 'shift', 'delta': 8, 'angle': 90, 'offset': 32}
    velocity, faults = SeismicGenerator((64, 64)).get_image([LAYER, fault])
    top_left = np.argmax(velocity[:, 5] == 3000)
    top_right = np.argmax(velocity[:, 60] == 3000)
    assert abs(int(top_left) - int(top_right)) == 8
    assert faults.any(axis=1).all()          # the fault crosses every row


def test_generator_is_reusable():
    gen = SeismicGenerator((64, 64))
    fault = {'type': 'shift', 'delta': 8, 'angle': 70, 'offset': 32}
    first = gen.get_image([LAYER, fault])
    gen.get_image([LAYER])
    again = gen.get_image([LAYER, fault])
    assert np.array_equal(first[0], again[0]) and np.array_equal(first[1], again[1])


def test_random_model_is_seeded():
    a = random_model(np.random.default_rng(3))
    b = random_model(np.random.default_rng(3))
    assert np.array_equal(a[0], b[0]) and a[1].sum() > 0


def test_dataset_and_model_shapes():
    images, labels = make_dataset(2, (96, 96), seed=0)
    assert images.min() >= 0 and images.max() <= 1
    assert set(np.unique(labels)) <= {0, 1}
    x = torch.from_numpy(images)[:, None]
    for cls in (models.PlainCNN, models.AutoEncoder, models.MultiScaleAE, models.Dense):
        assert cls().eval()(x).shape == (2, 2, 96, 96)
    assert models.predict(models.Dense(), make_dataset(1, (128, 128), seed=1)[0]).shape == (1, 128, 128)


def test_legacy_weights_load():
    net = models.LegacyAE().eval()
    assert models.n_params(net) == 29122
    with torch.no_grad():
        out = net(torch.zeros(1, 1, 64, 64))
    assert out.shape == (1, 1, 64, 64) and 0 <= float(out.min()) <= float(out.max()) <= 1


def test_scores_perfect_prediction():
    mask = np.eye(8)
    assert scores(mask, mask)['f1'] == 1.0


def test_f1_is_much_stricter_than_ssim():
    table = sweep()
    ssim_at, f1_at = table[:, 1], table[:, 2]
    assert f1_at[85] > 0.5 and f1_at[75] < 0.15
    assert ssim_at[75] > 3 * f1_at[75]
