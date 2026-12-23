"""The network of the 2019 study: one hidden layer, a few input features."""
import numpy as np
import torch
from torch import nn

FEATURES_1D = ('R', 'Z')
FEATURES_2D = ('R', 'Z', 'X', 'A')


def features(source_x, source_z, receiver_x, names):
    """Inputs for every (source, receiver) pair; receivers are on the surface.

    R source-receiver distance, Z source depth, X source position, A azimuth of
    the ray from the vertical. Arguments are broadcast against each other.
    """
    sx, sz, rx = np.broadcast_arrays(source_x, source_z, receiver_x)
    columns = {'R': lambda: np.hypot(sx - rx, sz), 'Z': lambda: sz, 'X': lambda: sx,
               'A': lambda: np.arctan2(rx - sx, sz)}
    return np.stack([columns[name]() for name in names], axis=-1).astype(np.float32)


class TravelTimeNet(nn.Module):
    def __init__(self, names, neurons, activation='tanh'):
        super().__init__()
        self.names = tuple(names)
        act = {'tanh': nn.Tanh, 'relu': nn.ReLU, 'sigmoid': nn.Sigmoid}[activation]
        self.net = nn.Sequential(nn.Linear(len(self.names), neurons), act(), nn.Linear(neurons, 1))
        # scaling constants, set by fit()
        for key, size in (('x_mean', len(self.names)), ('x_std', len(self.names)),
                          ('y_mean', 1), ('y_std', 1)):
            self.register_buffer(key, torch.zeros(size) if 'mean' in key else torch.ones(size))

    def forward(self, x):
        return self.net((x - self.x_mean) / self.x_std)[..., 0] * self.y_std + self.y_mean

    @torch.no_grad()
    def predict(self, x, batch=500_000):
        x = torch.from_numpy(x.reshape(-1, len(self.names)))
        return torch.cat([self(x[i:i + batch]) for i in range(0, len(x), batch)]).numpy()

    @property
    def n_params(self):
        return sum(p.numel() for p in self.parameters())


def fit(model, x, y, iterations=400, seed=0):
    """Full-batch L-BFGS with the log-cosh loss of the original notebooks."""
    torch.manual_seed(seed)
    for layer in model.net:
        if isinstance(layer, nn.Linear):
            layer.reset_parameters()
    x = torch.from_numpy(x.reshape(-1, x.shape[-1]))
    y = torch.from_numpy(np.asarray(y, np.float32).ravel())
    model.x_mean.copy_(x.mean(0))
    model.x_std.copy_(x.std(0).clamp_min(1e-6))
    model.y_mean.copy_(y.mean()[None])
    model.y_std.copy_(y.std()[None])
    target = (y - model.y_mean) / model.y_std
    inputs = (x - model.x_mean) / model.x_std
    opt = torch.optim.LBFGS(model.net.parameters(), lr=1.0, max_iter=iterations, history_size=50,
                            tolerance_grad=1e-9, tolerance_change=1e-12,
                            line_search_fn='strong_wolfe')

    def closure():
        opt.zero_grad()
        error = model.net(inputs)[:, 0] - target
        # scaled up so that the solver's tolerances are not reached too early
        loss = 100 * (error + nn.functional.softplus(-2 * error) - np.log(2.0)).mean()
        loss.backward()
        return loss

    opt.step(closure)
    return model
