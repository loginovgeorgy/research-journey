import numpy as np
import matplotlib.pyplot as plt


class SeismicGenerator(object):
    def __init__(self, image_shape, bg_vs=2000):
        """
        Generator of velocity models

        :param image_shape: shape of output image
        :param bg_vs: background of the model (most upper value for example)
        """
        self._shape = image_shape
        self._bg_vs = bg_vs

        self._x0 = 0
        self._y0 = 0

    def _wave_mask(self, trans, shape):
        period = float(self._shape[1]) / trans['n_periods']

        border = lambda x: trans['wave_h'] * np.sin(2 * np.pi * (x + trans['start_part'] * period + self._x0) /
                                                    period) + trans['depth'] + self._y0

        mask = np.fromfunction(lambda y, x: y > border(x), shape=shape)
        return mask

    def _add_wave(self, image, trans):
        out_image = image.copy()
        mask = self._wave_mask(trans, image.shape)
        mask = mask & (out_image == self._bg_vs)
        out_image[mask] = trans['velocity']
        # out_image[trans['depth'] + self._x0, :] = 2750

        return out_image

    def _get_blank(self, transforms):
        shifts = np.array([[tr['delta'], np.deg2rad(tr['angle'])] for tr in transforms if tr['type'] == 'shift'])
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
        image_mv = np.roll(image, -int(dh), axis=0)
        image_mv = np.roll(image_mv, int(dw), axis=1)
        return image_mv

    def _get_mask(self, image, tr):
        def _get_mask(y, x):
            mask = 0 > (tr['offset'] - x + self._x0) - (y - self._y0) * ctg
            if center is not None and length is not None:
                mask = mask & (y > self._y0 + center - (length//2)) & \
                       (y < self._y0 + center + (length//2))
            return mask

        center = tr.get('center')
        length = tr.get('length')
        ctg = 1 / np.tan(np.deg2rad(tr['angle']))
        mask = np.fromfunction(_get_mask, image.shape)
        return mask

    def _shift(self, image, mask, tr):
        image_mv = self._move(image, tr)
        image[mask] = image_mv[mask]

        return image

    def _new_edge(self, edge, mask):
        new_edge = np.diff(mask)
        new_edge = np.insert(new_edge, 0, new_edge[:, 0], axis=-1)
        return np.clip(edge+new_edge, 0, 1)

    def get_image(self, transformations):
        """
        Draw image by data
        :param transformations: list of dicts two types:
            1) layer - add new ground, replace only background under border line (sin)
            {
                'type': 'layer',
                'depth': int,
                    Depth of border
                'velocity': int,
                    Velocity of signal in the ground
                'n_periods': float,
                    Number of periods of sin function in image
                'start_part': float,
                    Part of period in start point
                'wave_h': int,
                    Height for sin function
            }
            2) shift - shift ground by line
            {
                'type': 'shift',
                'delta': int,
                    How much to move ground
                'angle': int,
                    Angle for shift in degrees
                'offset': int,
                    Where start shift
                Next two fields only for limited shift:
                'center': int,
                    Center of shift
                'length': int,
                    Length of shift
            }
        :return: np.ndarray, shape=(height, width)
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

        image = image[self._y0:self._y0+self._shape[0],
                      self._x0:self._x0 + self._shape[1]]
        edge = edge[self._y0:self._y0+self._shape[0],
                    self._x0:self._x0 + self._shape[1]]
        return image, edge


if __name__ == '__main__':
    sgen = SeismicGenerator((128, 128))

    transforms = [
        {'type': 'layer', 'depth': 72, 'n_periods': 1.5, 'wave_h': 8, 'start_part': 0.25, 'velocity': 4000},
        {'type': 'layer', 'depth': 60, 'n_periods': 2.0, 'wave_h': 4, 'start_part': 0.5, 'velocity': 3600},
        {'type': 'layer', 'depth': 40, 'n_periods': 1.0, 'wave_h': 4, 'start_part': 0.25, 'velocity': 3200},
        {'type': 'shift', 'delta': -5, 'angle': 80, 'offset': 80, 'center': 64, 'length': 32},
        {'type': 'shift', 'delta': 20, 'angle': 100, 'offset': 60, },
        {'type': 'layer', 'depth': 32, 'n_periods': 2.0, 'wave_h': 16, 'start_part': 0.75, 'velocity': 2800},
    ]

    vmodel, edge = sgen.get_image(transforms)

    plt.subplot(1, 2, 1)
    plt.imshow(vmodel, cmap='jet', interpolation='nearest')
    plt.colorbar()
    plt.grid()

    plt.subplot(1, 2, 2)
    plt.imshow(edge, cmap='gray')
    plt.grid()

    plt.show()