"""Decomposition of a trace into asymmetric Gaussian chirplets.

An atom has seven parameters: amplitude, envelope decay, envelope asymmetry,
arrival time, frequency, chirp rate and phase. Atoms are found one at a time in
the residual (matching pursuit) and fitted by least squares, as in
``sepAGCM.m`` / ``AGCMfreq_bestStep.m``; here all seven are refined together.
"""
from pathlib import Path

import numpy as np
from scipy.optimize import least_squares
from scipy.signal import hilbert

SKEW = 4.0      # sharpness of the change between the two sides of the envelope
NAMES = ('amplitude', 'decay', 'asymmetry', 'time', 'frequency', 'chirp', 'phase')


def atom(t, p, skew=SKEW):
    """``p`` in the order of ``NAMES``; time in s, frequency in Hz, chirp in Hz/s."""
    amplitude, decay, asymmetry, tau, frequency, chirp, phase = p
    d = t - tau
    envelope = amplitude * np.exp(-decay * (1 - asymmetry * np.tanh(skew * decay ** 0.5 * d)) * d * d)
    return envelope * np.cos(2 * np.pi * (frequency * d + 0.5 * chirp * d * d) + phase)


def _first_guess(t, residual):
    analytic = hilbert(residual)
    envelope = np.abs(analytic)
    k = int(envelope.argmax())
    peak = envelope[k]
    above = envelope > peak / 2
    a = k
    while a > 0 and above[a - 1]:
        a -= 1
    b = k
    while b < len(t) - 1 and above[b + 1]:
        b += 1
    dt = t[1] - t[0]
    half = max((b - a) * dt / 2, 2 * dt)
    decay = np.log(2) / half ** 2
    phase = np.unwrap(np.angle(analytic[a:b + 1]))
    frequency = (np.polyfit(t[a:b + 1], phase, 1)[0] / (2 * np.pi)) if b - a > 2 else 0.1 / dt
    return np.array([peak, decay, 0.0, t[k], abs(frequency), 0.0, np.angle(analytic[k])])


def fit_atom(t, residual):
    """The atom that best explains the strongest part of the residual."""
    guess = _first_guess(t, residual)
    duration = t[-1] - t[0]
    nyquist = 0.5 / (t[1] - t[0])
    low = np.array([0, 1 / duration ** 2, -0.95, t[0], 0, -nyquist / 0.05, -4 * np.pi])
    high = np.array([10 * guess[0] + 1e-12, 1e8, 0.95, t[-1], nyquist, nyquist / 0.05, 4 * np.pi])
    start = np.clip(guess, low, high)
    scale = np.array([guess[0] + 1e-12, guess[1], 0.3, 0.3 / guess[1] ** 0.5,
                      0.1 * guess[4] + 1, guess[1] ** 0.5 * 5, 1.0])
    half = 3 / guess[1] ** 0.5
    window = np.abs(t - guess[3]) < half
    fit = least_squares(lambda p: atom(t[window], p) - residual[window], start, bounds=(low, high),
                        x_scale=scale, max_nfev=200)
    return fit.x


def refine(t, trace, atoms):
    """Fit all atoms together, starting from the ones found one by one."""
    start = atoms.ravel()
    nyquist = 0.5 / (t[1] - t[0])
    low = np.tile([0, 0, -0.95, t[0], 0, -nyquist / 0.05, -np.inf], len(atoms))
    high = np.tile([np.inf, 1e8, 0.95, t[-1], nyquist, nyquist / 0.05, np.inf], len(atoms))
    scale = np.tile([0.5, 1000, 0.3, 0.005, 3, 50, 0.5], len(atoms))
    fit = least_squares(
        lambda p: sum(atom(t, q) for q in p.reshape(-1, 7)) - trace,
        np.clip(start, low, high), bounds=(low, high), x_scale=scale, max_nfev=200)
    return fit.x.reshape(-1, 7)


def decompose(t, trace, max_atoms=10, stop=0.05, joint=True):
    """Atoms (n, 7) and the residual. Stops when ``stop`` of the energy is left."""
    residual = np.asarray(trace, float).copy()
    energy = (residual ** 2).sum()
    atoms = []
    for _ in range(max_atoms):
        if (residual ** 2).sum() <= stop * energy:
            break
        p = fit_atom(t, residual)
        part = atom(t, p)
        if (residual - part) @ (residual - part) >= residual @ residual:
            break
        atoms.append(p)
        residual = residual - part
    atoms = np.array(atoms).reshape(-1, 7)
    if joint and len(atoms) > 1:
        atoms = refine(t, np.asarray(trace, float), atoms)
        residual = trace - sum(atom(t, p) for p in atoms)
    return atoms, residual


TRUE_ATOMS = np.array([
    [1.0, 3000, 0.4, 0.10, 40, 100, 0.5],
    [0.7, 1500, -0.3, 0.19, 25, -60, -1.0],
    [0.5, 6000, 0.0, 0.215, 70, 0, 2.0],
])


def main():
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    results = Path(__file__).resolve().parent / 'results'
    results.mkdir(exist_ok=True)
    t = np.arange(0, 0.35, 0.001)
    clean = sum(atom(t, p) for p in TRUE_ATOMS)
    trace = clean + 0.05 * np.random.default_rng(0).standard_normal(len(t))
    greedy = decompose(t, trace, max_atoms=3, stop=0.0, joint=False)[1]
    atoms, residual = decompose(t, trace, max_atoms=3, stop=0.0)
    order = np.argsort(atoms[:, 3])
    atoms = atoms[order]

    lines = ['Three overlapping atoms in noise (standard deviation 0.05), found in order of strength.',
             '', '| parameter | ' + ' | '.join(f'atom {i + 1}: true / found' for i in range(3)) + ' |',
             '|---' * 4 + '|']
    for j, name in enumerate(NAMES):
        cells = []
        for true, found in zip(TRUE_ATOMS, atoms):
            value = found[j]
            if name == 'phase':
                value = np.angle(np.exp(1j * value))
            cells.append(f'{true[j]:g} / {value:.3g}')
        lines.append(f'| {name} | ' + ' | '.join(cells) + ' |')
    error = np.sqrt(np.mean((trace - residual - clean) ** 2))
    lines += ['', f'RMS error of the rebuilt signal: {error:.3f} (noise: 0.050); without the joint '
              f'refinement {np.sqrt(np.mean((trace - greedy - clean) ** 2)):.3f}.']
    text = '\n'.join(lines) + '\n'
    (results / 'atoms.md').write_text(text, encoding='utf-8')
    print(text)

    fig, axes = plt.subplots(3, 1, figsize=(9, 6.5), sharex=True)
    axes[0].plot(t, trace, 'k', lw=0.8, label='input')
    axes[0].plot(t, trace - residual, 'r', lw=0.8, label='sum of atoms')
    axes[0].legend(fontsize=8)
    for i, p in enumerate(atoms):
        axes[1].plot(t, atom(t, p), lw=0.9, label=f'atom {i + 1}')
    axes[1].legend(fontsize=8)
    axes[2].plot(t, residual, 'k', lw=0.8)
    axes[2].set_ylim(axes[0].get_ylim())
    axes[2].set_title('residual', fontsize=9)
    axes[2].set_xlabel('time, s')
    fig.tight_layout()
    fig.savefig(results / 'decomposition.png', dpi=95)


if __name__ == '__main__':
    main()
