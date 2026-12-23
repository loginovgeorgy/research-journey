"""Layered velocity models with faults.

``SeismicGenerator`` is the 2018-2019 class (``unsorted/start/sgen.py``), kept as
written except for one fix: the padding offsets are reset on every call.
``random_model`` is new: it samples the parameters for training.
"""
import numpy as np


class SeismicGenerator:
    def __init__(self, image_shape, bg_vs=2000):
        """
        :param image_shape: shape of the output image
        :param bg_vs: background velocity of the model
        """
        self._shape = image_shape
        self._bg_vs = bg_vs
        self._x0 = 0
        self._y0 = 0

    def _wave_mask(self, trans, shape):
        period = float(self._shape[1]) / trans['n_periods']

        def border(x):
            phase = 2 * np.pi * (x + trans['start_part'] * period + self._x0) / period
            return trans['wave_h'] * np.sin(phase) + trans['depth'] + self._y0

        return np.fromfunction(lambda y, x: y > border(x), shape=shape)

    def _add_wave(self, image, trans):
        out_image = image.copy()
        mask = self._wave_mask(trans, image.shape) & (out_image == self._bg_vs)
        out_image[mask] = trans['velocity']
        return out_image

    def _get_blank(self, transforms):
        self._x0 = self._y0 = 0  # fix: offsets used to survive between calls
        shifts = np.array([[tr['delta'], np.deg2rad(tr['angle'])]
                           for tr in transforms if tr['type'] == 'shift'])
        if shifts.size > 0:
            dh = shifts[:, 0] * np.sin(shifts[:, 1])
            dw = shifts[:, 0] * np.cos(shifts[:, 1])
            w_neg = np.ceil(dw[dw > 0]).sum(dtype=int)
            w_pos = -np.ceil(dw[dw < 0]).sum(dtype=int)
            h_pos = np.ceil(dh[dh > 0]).sum(dtype=int)
            h_neg = -np.ceil(dh[dh < 0]).sum(dtype=int)
            self._x0 = w_neg
            self._y0 = h_neg
            image = np.zeros((self._shape[0] + h_pos + h_neg,
                              self._shape[1] + w_pos + w_neg))
        else:
            image = np.zeros(self._shape)
        image.fill(self._bg_vs)
        return image

    def _move(self, image, tr):
        dw = np.cos(np.deg2rad(tr['angle'])) * tr['delta']
        dh = np.sin(np.deg2rad(tr['angle'])) * tr['delta']
        return np.roll(np.roll(image, -int(dh), axis=0), int(dw), axis=1)

    def _get_mask(self, image, tr):
        ctg = 1 / np.tan(np.deg2rad(tr['angle']))
        center = tr.get('center')
        length = tr.get('length')

        def inside(y, x):
            mask = 0 > (tr['offset'] - x + self._x0) - (y - self._y0) * ctg
            if center is not None and length is not None:
                mask = (mask & (y > self._y0 + center - (length // 2))
                        & (y < self._y0 + center + (length // 2)))
            return mask

        return np.fromfunction(inside, image.shape)

    def _shift(self, image, mask, tr):
        image_mv = self._move(image, tr)
        image[mask] = image_mv[mask]
        return image

    def _new_edge(self, edge, mask):
        new_edge = np.diff(mask)
        new_edge = np.insert(new_edge, 0, new_edge[:, 0], axis=-1)
        return np.clip(edge + new_edge, 0, 1)

    def get_image(self, transformations):
        """Apply layers and faults in order.

        Each item is either
        ``{'type': 'layer', 'depth', 'velocity', 'n_periods', 'start_part', 'wave_h'}``
        (fills the remaining background below a sinusoidal boundary) or
        ``{'type': 'shift', 'delta', 'angle', 'offset'[, 'center', 'length']}``
        (a fault). Layers listed after a fault are not displaced by it.

        :return: velocity model and fault mask, both of ``image_shape``
        """
        image = self._get_blank(transformations)
        edge = np.zeros_like(image)
        for tr in transformations:
            if tr['type'] == 'layer':
                image = self._add_wave(image, tr)
            if tr['type'] == 'shift':
                mask = self._get_mask(image, tr)
                image = self._shift(image, mask, tr)
                edge = self._shift(edge, mask, tr)
                edge = self._new_edge(edge, mask)

        window = (slice(self._y0, self._y0 + self._shape[0]),
                  slice(self._x0, self._x0 + self._shape[1]))
        return image[window], edge[window]


def random_model(rng, shape=(96, 96), n_faults=None):
    """Random layered model with 1-3 faults. Returns (velocity, fault_mask)."""
    height, width = shape
    n_periods = rng.uniform(0.3, 1.5)
    start = rng.uniform(0, 1)
    wave_h = rng.uniform(0, 7)

    depths, depth = [], -8.0
    while depth < height + 8:
        depth += rng.uniform(5, 14)
        depths.append(depth)

    # A layer only fills what is still background, so the deepest one goes first.
    layers = [{'type': 'layer', 'depth': d, 'velocity': rng.uniform(2200, 4500),
               'n_periods': n_periods, 'start_part': start + rng.uniform(-0.03, 0.03),
               'wave_h': wave_h} for d in reversed(depths)]

    if n_faults is None:
        n_faults = int(rng.integers(1, 4))
    dip = rng.uniform(62, 118)
    faults = [{'type': 'shift',
               'delta': int(rng.integers(4, 13) * rng.choice([-1, 1])),
               'angle': float(dip + rng.uniform(-8, 8)),
               'offset': float(rng.uniform(0.1, 0.9) * width)}
              for _ in range(n_faults)]

    return SeismicGenerator(shape).get_image(layers + faults)
