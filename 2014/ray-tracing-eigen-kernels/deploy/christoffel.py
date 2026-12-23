"""Phase velocities, polarisations and ray velocities for many directions.

The 2014 kernels (``Eigs_IPP.cpp``, ``Eigs_MKL.cpp``) in NumPy: solve the 3x3
Christoffel eigenproblem for a grid of wave normals, then get group (ray)
velocities from the polarisations. Three ways of solving it are compared.
"""
import time
from pathlib import Path

import numpy as np

# the matrix of the 2014 code: density-normalised stiffness, (km/s)^2
C_2014 = np.array([
    [6.7276, 1.3276, -1.15801282058808, 0, 0, 0],
    [1.3276, 6.7276, -1.15801282058808, 0, 0, 0],
    [-1.15801282058808, -1.15801282058808, 4.84, 0, 0, 0],
    [0, 0, 0, 2.25, 0, 0],
    [0, 0, 0, 0, 2.25, 0],
    [0, 0, 0, 0, 0, 2.7]])
VOIGT = np.array([[0, 5, 4], [5, 1, 3], [4, 3, 2]])


def tensor(c):
    """The 3x3x3x3 stiffness tensor from the 6x6 Voigt matrix."""
    return c[VOIGT[:, :, None, None], VOIGT[None, None, :, :]]


def directions(n_azimuth, n_polar):
    """Unit normals on a grid of angles, shape (n_azimuth * n_polar, 3)."""
    a, b = np.meshgrid(np.linspace(0, np.pi, n_azimuth), np.linspace(0, np.pi, n_polar),
                       indexing='ij')
    return np.stack([np.sin(b) * np.cos(a), np.sin(b) * np.sin(a), np.cos(b)], axis=-1).reshape(-1, 3)


def christoffel(c, normals):
    """Gamma_jl = c_ijkl n_i n_k for every normal, shape (n, 3, 3)."""
    return np.einsum('ijkl,ni,nk->njl', tensor(c), normals, normals, optimize=True)


def eigen_loop(gamma):
    """One LAPACK call per direction."""
    values = np.empty((len(gamma), 3))
    vectors = np.empty((len(gamma), 3, 3))
    for k, g in enumerate(gamma):
        values[k], vectors[k] = np.linalg.eigh(g)
    return values, vectors


def eigen_batched(gamma):
    """One call for all directions."""
    return np.linalg.eigh(gamma)


def eigen_closed_form(gamma):
    """Trigonometric roots of the characteristic cubic, vectors by cross products.

    Returns eigenvalues in ascending order. For (nearly) equal eigenvalues the
    eigenvectors are not unique; those directions are passed to LAPACK.
    """
    q = np.trace(gamma, axis1=1, axis2=2) / 3
    b = gamma - q[:, None, None] * np.eye(3)
    p = np.sqrt(np.einsum('nij,nij->n', b, b) / 6)
    safe = np.where(p > 0, p, 1)
    r = np.clip(np.linalg.det(b / safe[:, None, None]) / 2, -1, 1)
    phi = np.arccos(r) / 3
    largest = q + 2 * p * np.cos(phi)
    smallest = q + 2 * p * np.cos(phi + 2 * np.pi / 3)
    values = np.stack([smallest, 3 * q - largest - smallest, largest], axis=1)

    vectors = np.empty_like(gamma)
    for k in (0, 2):
        m = gamma - values[:, k, None, None] * np.eye(3)
        crosses = np.stack([np.cross(m[:, 0], m[:, 1]), np.cross(m[:, 0], m[:, 2]),
                            np.cross(m[:, 1], m[:, 2])], axis=1)
        norms = np.linalg.norm(crosses, axis=2)
        best = norms.argmax(axis=1)
        rows = np.arange(len(m))
        vectors[:, :, k] = crosses[rows, best] / np.maximum(norms[rows, best], 1e-300)[:, None]
    vectors[:, :, 1] = np.cross(vectors[:, :, 2], vectors[:, :, 0])

    gap = np.minimum(values[:, 1] - values[:, 0], values[:, 2] - values[:, 1])
    close = gap < 1e-4 * np.abs(q)
    if close.any():
        values[close], vectors[close] = np.linalg.eigh(gamma[close])
    return values, vectors


SOLVERS = {'loop': eigen_loop, 'batched': eigen_batched, 'closed form': eigen_closed_form}


def velocities(c, normals, solver=eigen_batched):
    """Phase velocity, polarisation and group velocity vector of the three waves.

    Waves are ordered from the slowest to the fastest (the last one is qP).
    Shapes: (n, 3), (n, 3, 3) with vectors in columns, (n, 3, 3) with the group
    velocity of wave k in ``group[:, :, k]``.
    """
    values, vectors = solver(christoffel(c, normals))
    phase = np.sqrt(values)
    group = np.einsum('ijkl,nk,njw,nlw->niw', tensor(c), normals, vectors, vectors,
                      optimize=True) / phase[:, None, :]
    return phase, vectors, group


def main():
    results = Path(__file__).resolve().parent / 'results'
    results.mkdir(exist_ok=True)
    normals = directions(400, 400)
    gamma = christoffel(C_2014, normals)
    reference = np.linalg.eigh(gamma)[0]
    lines = [f'{len(gamma)} directions, time of the eigenproblem only.', '',
             '| solver | time, s | largest relative error of the eigenvalues |', '|---|---|---|']
    for name, solver in SOLVERS.items():
        start = time.perf_counter()
        values, _ = solver(gamma)
        seconds = time.perf_counter() - start
        error = np.max(np.abs(values - reference) / reference)
        lines.append(f'| {name} | {seconds:.3f} | {error:.1e} |')
    text = '\n'.join(lines) + '\n'
    (results / 'timing.md').write_text(text, encoding='utf-8')
    print(text)

    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    polar = np.linspace(0, 2 * np.pi, 721)
    plane = np.stack([np.sin(polar), 0 * polar, np.cos(polar)], axis=1)
    phase, _, group = velocities(C_2014, plane)
    fig, (left, right) = plt.subplots(1, 2, figsize=(9, 4.4))
    for k, name in enumerate(('slow shear', 'fast shear', 'qP')):
        left.plot(phase[:, k] * plane[:, 0], phase[:, k] * plane[:, 2], lw=1, label=name)
        right.plot(group[:, 0, k], group[:, 2, k], '.', ms=1.5, label=name)
    for ax, title in ((left, 'phase velocity, km/s'), (right, 'ray (group) velocity, km/s')):
        ax.set_aspect('equal')
        ax.set_title(title, fontsize=10)
        ax.set_xlabel('horizontal')
    left.set_ylabel('vertical')
    left.legend(fontsize=8, loc='center')
    fig.tight_layout()
    fig.savefig(results / 'velocities.png', dpi=100)


if __name__ == '__main__':
    main()
