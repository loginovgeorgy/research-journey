"""Interactive window: build a wavelet, add noise, filter it, see the spectra.

The MATLAB GUI of 2014 with Matplotlib widgets.

    python app.py             # opens the window
    python app.py --save x.png
"""
import argparse

import matplotlib
import numpy as np

import signals

DT = 0.001
T = np.arange(0, 0.5, DT)
WAVELETS = {
    'Ricker': lambda f, a: signals.ricker(T, 1.0, f, 0.2),
    'Berlage': lambda f, a: signals.berlage(T, 1.0, f, 0.18, a),
    'Puzyrev': lambda f, a: signals.puzyrev(T, 1.0, f, 0.2, a ** 0.5),
    'chirplet': lambda f, a: signals.chirplet(T, 1.0, f, 0.2, a, asymmetry=0.4, chirp=300),
}


class App:
    def __init__(self, plt):
        from matplotlib.widgets import RadioButtons, RangeSlider, Slider
        self.fig, (self.time, self.freq) = plt.subplots(2, 1, figsize=(9, 7))
        self.fig.subplots_adjust(left=0.22, bottom=0.3)
        self.noise = np.random.default_rng(0).standard_normal(len(T))

        self.wavelet = RadioButtons(self.fig.add_axes([0.02, 0.65, 0.14, 0.2]), list(WAVELETS))
        self.kind = RadioButtons(self.fig.add_axes([0.02, 0.4, 0.14, 0.17]), ['band', 'low', 'high'])

        def slider(y, label, low, high, value):
            return Slider(self.fig.add_axes([0.28, y, 0.6, 0.025]), label, low, high, valinit=value)

        self.f = slider(0.19, 'frequency, Hz', 5, 120, 35)
        self.alpha = slider(0.15, 'decay', 200, 5000, 1500)
        self.level = slider(0.11, 'noise', 0, 1, 0.15)
        self.pass_range = RangeSlider(self.fig.add_axes([0.28, 0.07, 0.6, 0.025]), 'pass, Hz', 1, 200,
                                      valinit=(15, 70))
        self.taper = slider(0.03, 'slope width, Hz', 1, 40, 10)

        self.raw_line, = self.time.plot(T, T * 0, color='0.6', lw=0.8, label='input')
        self.out_line, = self.time.plot(T, T * 0, 'k', lw=1.1, label='filtered')
        self.time.set_ylim(-1.8, 1.8)
        self.time.set_xlabel('time, s')
        self.time.legend(loc='upper right', fontsize=8)
        freq = np.fft.rfftfreq(len(T), DT)
        self.raw_spec, = self.freq.plot(freq, freq * 0, color='0.6', lw=0.8, label='input')
        self.out_spec, = self.freq.plot(freq, freq * 0, 'k', lw=1.1, label='filtered')
        self.filter_line, = self.freq.plot(freq, freq * 0, 'r--', lw=0.9, label='filter')
        self.freq.set_xlim(0, 200)
        self.freq.set_ylim(0, 1.1)
        self.freq.set_xlabel('frequency, Hz')
        self.freq.legend(loc='upper right', fontsize=8)

        for widget in (self.f, self.alpha, self.level, self.pass_range, self.taper):
            widget.on_changed(self.update)
        self.wavelet.on_clicked(self.update)
        self.kind.on_clicked(self.update)
        self.update()

    def corners(self):
        low, high = self.pass_range.val
        width = self.taper.val
        kind = self.kind.value_selected
        if kind == 'band':
            return kind, [max(low - width, 0), low, high, high + width]
        if kind == 'low':
            return kind, [high, high + width]
        return kind, [max(low - width, 0), low]

    def update(self, *_):
        clean = WAVELETS[self.wavelet.value_selected](self.f.val, self.alpha.val)
        self.raw = clean + self.level.val * self.noise
        kind, corners = self.corners()
        self.filtered = signals.apply(self.raw, DT, kind, corners)
        self.raw_line.set_ydata(self.raw)
        self.out_line.set_ydata(self.filtered)
        freq, before = signals.spectrum(self.raw, DT)
        top = max(before.max(), 1e-12)
        self.raw_spec.set_ydata(before / top)
        self.out_spec.set_ydata(signals.spectrum(self.filtered, DT)[1] / top)
        self.filter_line.set_ydata(signals.response(freq, kind, corners))
        self.fig.canvas.draw_idle()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--save', help='write the window to a picture instead of opening it')
    args = parser.parse_args()
    if args.save:
        matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    app = App(plt)
    if args.save:
        app.fig.savefig(args.save, dpi=90)
    else:
        plt.show()


if __name__ == '__main__':
    main()
