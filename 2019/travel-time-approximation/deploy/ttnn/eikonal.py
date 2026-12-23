"""First-order fast sweeping solver for the 2D eikonal equation.

All sources are solved at once: a Gauss-Seidel sweep runs over the anti-diagonals
of the grid, and every node on a diagonal is updated in one array operation.
"""
import numpy as np


def solve(velocity, sources, h, init_radius=5, tol=1e-6, max_cycles=20):
    """Travel times from each source to every node.

    ``velocity`` is (nz, nx), ``sources`` a list of (iz, ix) nodes, ``h`` the grid
    step. Returns (sources, nz, nx). Nodes within ``init_radius`` steps of a source
    are set analytically to limit the error of the point singularity.
    """
    slow = 1.0 / np.asarray(velocity, float)
    nz, nx = slow.shape
    big = 1e9
    t = np.full((len(sources), nz + 2, nx + 2), big)
    iz, ix = np.mgrid[0:nz, 0:nx]
    for k, (sz, sx) in enumerate(sources):
        r = np.hypot(iz - sz, ix - sx)
        near = r <= init_radius
        t[k, 1:-1, 1:-1][near] = r[near] * h * 0.5 * (slow[near] + slow[sz, sx])
    fixed = t[:, 1:-1, 1:-1] < big

    diagonals = []
    for d in range(nz + nx - 1):
        i = np.arange(max(0, d - nx + 1), min(nz, d + 1))
        diagonals.append((i, d - i))
    # the four sweep directions as mirrored index sets
    orders = [[(i if down else nz - 1 - i, j if right else nx - 1 - j) for i, j in diagonals]
              for down in (True, False) for right in (True, False)]

    for _ in range(max_cycles):
        before = t[:, 1:-1, 1:-1].copy()
        for order in orders:
            for i, j in order:
                a = np.minimum(t[:, i, j + 1], t[:, i + 2, j + 1])
                b = np.minimum(t[:, i + 1, j], t[:, i + 1, j + 2])
                f = slow[i, j] * h
                diff = np.abs(a - b)
                two_sided = 0.5 * (a + b + np.sqrt(np.maximum(2 * f * f - diff * diff, 0)))
                new = np.where(diff >= f, np.minimum(a, b) + f, two_sided)
                old = t[:, i + 1, j + 1]
                t[:, i + 1, j + 1] = np.where(fixed[:, i, j], old, np.minimum(old, new))
        if np.abs(before - t[:, 1:-1, 1:-1]).max() < tol:
            break
    return t[:, 1:-1, 1:-1]
