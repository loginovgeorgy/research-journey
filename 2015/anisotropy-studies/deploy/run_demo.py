"""Thomsen's approximation against the exact solution, and 3C wave separation."""
from pathlib import Path

import matplotlib
import matplotlib.pyplot as plt
import numpy as np

import separation as sep
import vti

RESULTS = Path(__file__).resolve().parent / 'results'
VP, VS, RHO = 5000.0, 2000.0, 2500.0


def medium(percent):
    """The series of the 2015 script: C44 down, C11 and C66 up by the same share."""
    return vti.perturb(vti.isotropic(VP, VS, RHO), l=-percent, a=percent, n=percent)


def errors(m):
    """Largest error of the approximate ray speed, m/s, and largest polarization angle."""
    theta = np.linspace(0, np.pi / 2, 181)
    truth, approximate = vti.exact(m, RHO, theta), vti.weak_anisotropy(m, RHO, theta)
    out = {}
    for wave in vti.WAVES:
        speed, angle = approximate[wave]
        folded = np.arctan2(np.abs(np.sin(angle)), np.abs(np.cos(angle)))     # by symmetry
        out[wave] = np.abs(speed - vti.ray_velocity(m, RHO, wave, folded)).max()
    normal = np.stack([np.sin(theta), 0 * theta, np.cos(theta)], axis=1)
    cosine = np.abs((truth['qP'][2] * normal).sum(axis=1))
    out['polarization'] = np.degrees(np.arccos(np.clip(cosine, 0, 1))).max()
    return out


def main():
    matplotlib.use('Agg')
    RESULTS.mkdir(exist_ok=True)
    lines = ['C44 reduced and C11, C66 increased by the same share of an isotropic medium '
             f'(vp {VP:.0f}, vs {VS:.0f} m/s).', '',
             '| change, % | epsilon | delta | gamma | error qP, m/s | error qSV, m/s | error SH, m/s '
             '| qP polarization off the wave normal, deg |', '|---' * 8 + '|']
    for percent in (2, 5, 10, 20):
        m = medium(percent)
        _, _, eps, delta, gamma = vti.thomsen(m, RHO)
        e = errors(m)
        mark = ' (triplicated)' if vti.triplicates(m, RHO, 'qSV') else ''
        lines.append(f'| {percent} | {eps:.3f} | {delta:.3f} | {gamma:.3f} | {e["qP"]:.0f} '
                     f'| {e["qSV"]:.0f}{mark} | {e["SH"]:.0f} | {e["polarization"]:.1f} |')

    t, u, p, s = sep.record()
    axes = sep.covariance_axes(u)
    lines += ['', 'Share of the wave energy on one component of a three-component record:', '',
              '| | P | S |', '|---|---|---|']
    for name, matrix in (('as recorded', np.eye(3)), ('rotated to principal axes', axes),
                         ('transposed matrix, as in the 2015 script', axes.T)):
        lines.append(f'| {name} | {sep.purity(p @ matrix):.2f} | {sep.purity(s @ matrix):.2f} |')
    text = '\n'.join(lines) + '\n'
    (RESULTS / 'results.md').write_text(text, encoding='utf-8')
    print(text)

    m = medium(20)
    theta = np.linspace(0, np.pi / 2, 181)
    truth, approximate = vti.exact(m, RHO, theta), vti.weak_anisotropy(m, RHO, theta)
    offsets = np.linspace(1, 3000, 300)
    fig, axs = plt.subplots(1, 3, figsize=(13, 4.2))
    for wave, color in zip(vti.WAVES, ('k', 'tab:red', 'tab:blue')):
        _, ray, _ = truth[wave]
        axs[0].plot(ray[:, 0] / 1000, ray[:, 1] / 1000, color=color, label=wave)
        speed, angle = approximate[wave]
        axs[0].plot(speed * np.sin(angle) / 1000, speed * np.cos(angle) / 1000, '--', color=color, lw=0.9)
        axs[1].plot(offsets, vti.effective_velocity(m, RHO, wave, 1000.0, offsets), color=color, label=wave)
    axs[0].set_aspect('equal')
    axs[0].set_xlim(0, 6)
    axs[0].set_xlabel('km/s')
    axs[0].set_title('ray velocity: exact (solid), Thomsen (dashed), 20%', fontsize=9)
    axs[0].legend(fontsize=8)
    axs[1].set_xlabel('largest offset used, m (source 1000 m deep)')
    axs[1].set_title('best single velocity, m/s', fontsize=9)
    axs[1].legend(fontsize=8)
    rotated = sep.rotate(u)
    for i in range(3):
        axs[2].plot(t, u[:, i] + 3 - 0.9 * i, color='0.55', lw=0.7)
        axs[2].plot(t, rotated[:, i] - 0.9 * i, 'k', lw=0.7)
    axs[2].set_yticks([2.1, -0.9], ['recorded', 'rotated'])
    axs[2].set_xlabel('time, s')
    axs[2].set_title('P (0.15 s) and S (0.35 s)', fontsize=9)
    fig.tight_layout()
    fig.savefig(RESULTS / 'anisotropy.png', dpi=95)


if __name__ == '__main__':
    main()
