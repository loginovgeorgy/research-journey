"""Travel-time tables between a grid of sources and receivers on the surface."""
import numpy as np

from .eikonal import solve
from .models import H, N
from .network import features


class Tables:
    """Times on the full grid, computed from the receivers (by reciprocity)."""

    def __init__(self, velocity, receiver_step=1):
        self.velocity = velocity
        self.rx_nodes = np.arange(0, velocity.shape[1], receiver_step)
        self.receiver_x = self.rx_nodes * H
        self.times = solve(velocity, [(0, i) for i in self.rx_nodes], H).astype(np.float32)

    def nodes(self, step, top=False):
        """Source nodes of a sub-grid; the surface row is left out (no depth).

        ``top`` adds the first row below the surface, so that a coarse training
        grid covers the whole area instead of extrapolating upwards.
        """
        depths = np.arange(step, N, step)
        if top:
            depths = np.union1d([1], depths)
        iz, ix = np.meshgrid(depths, np.arange(0, N, step), indexing='ij')
        return iz.ravel(), ix.ravel()

    def samples(self, step, names):
        """Network inputs and times (sources, receivers) on the sub-grid."""
        iz, ix = self.nodes(step, top=True)
        x = features(ix[:, None] * H, iz[:, None] * H, self.receiver_x[None, :], names)
        return x, self.times[:, iz, ix].T

    def constant_velocity(self, step):
        """Best single velocity for the straight-ray times on the sub-grid."""
        r, t = self.samples(step, ('R',))
        r = r[..., 0]
        return float((r * r).sum() / (r * t).sum())
