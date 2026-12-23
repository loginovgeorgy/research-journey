import numpy as np
import pylab as plt
from tqdm import tqdm_notebook as tqdm


def _moving_average_left(signal, window, squeeze_window=True):
    ns = len(signal)
    average = np.zeros(signal.shape)
    if squeeze_window:
        range_start = 1
    else:
        range_start = window
    for i in range(range_start, ns):
        jfrom = max([(i-window), 0])
        temp = signal[jfrom:i]
        
        average[i] = temp.mean()
    return average


def _moving_average_right(signal, window, squeeze_window=True):
    ns = len(signal)
    average = np.zeros(signal.shape)
    
    if squeeze_window:
        range_end = ns - window
    else:
        range_end = ns
        
    for i in range(range_end):
        jto = min([ns,(i+window)])
        temp = signal[i:jto]
        average[i] = temp.mean()

    return average


WINDOW_TYPE_AVERAGING = {'left': _moving_average_left,
                         'right': _moving_average_right}




def moving_average(signal, window_type='right', window=1):
    ns = len(signal)
    if window <= 0:
        print('Длина окна должна быть больше нуля')
        return signal
    if window >= ns:
        print('Длина окна больше длины сигнала')
        return signal

    averaging_func = WINDOW_TYPE_AVERAGING[window_type]
    average = averaging_func(signal, window)

    return average

def detection_sta_lta(signal, ns, nl, eps=1e-16):
    eps = 1e-16
    sta = moving_average(signal ** 2, window=ns, window_type='left')
    lta = moving_average(signal ** 2, window=nl, window_type='left')
    lta += eps
    d = sta / lta
    d_diff = np.gradient(d)
    d_diff[:2] = 0
#     d_diff[0:nl+1] = 0
    detection = np.abs(d_diff)
    
    return detection, (sta, lta)

def detection_mer(signal, ns, eps=1e-16):
    mer_window_left = moving_average(signal ** 2, window=ns, window_type='left')
    mer_window_right = moving_average(signal ** 2, window=ns, window_type='right')
    
    d = mer_window_right / (mer_window_left + eps)
#     d[:ns] = 1
    d[:2] = 1
    detection = (np.abs(signal)*d)**3
    return detection, (mer_window_left, mer_window_right, d)

def detection_em(signal, ns, eps=1e-16):
    s_diff = np.gradient(signal)
    h = moving_average(np.abs(s_diff), window=ns, window_type='left')
    h_log = np.log10(h + eps)
    d = np.gradient(h_log)
    d[:ns] = 0
    detection = np.abs(d)
    h_log[:ns] = 0
    return detection, (h, h_log)
    

def edge_preserve_smoothing(signal, window, verbose=False):
    if window<=0:
        return signal
    ns = len(signal)
    eps_avg = np.zeros(ns)
    for i in range(ns):
        jfrom = max([i - window + 1, 0])
        interval = np.arange(jfrom, i+1)
        _avg = np.zeros(len(interval))
        _std = np.zeros(len(interval))
        if verbose:
            print(i, interval)
        for j, jfrom in enumerate(interval):
            jto = min([jfrom + window, ns])

            temp_signal = signal[jfrom:jto]
            _avg[j] = temp_signal.mean()
            _std[j] = temp_signal.std()
            if verbose:
                print("\t {} {:.2f} {:.2f}".format(str((np.arange(jfrom,jto))), _avg[j], _std[j]))

#         eps_avg[i] = _avg[np.where(_std==_std.min())[0]].min()
        eps_avg[i] = _avg[_std.argmin()]
    return eps_avg

def get_pick(detection, threshhold, normalize=True):
    detection /= np.abs(detection).max()
    if detection.max() < threshhold:
        threshhold = detection.max()
    pick = np.where(detection>=threshhold)[0][0]
    return pick


def debug_detection_sta_lta(signal, ns, k, threshhold=.3):
    
    
    nl = np.int32(np.round(ns*k))
    detection, (sta, lta) = detection_sta_lta(signal, ns, nl)
    if detection.max() < threshhold:
        threshhold = detection.max()
        
    jp_d = np.where(detection>=threshhold)[0][0]
    plt.figure(figsize=(10,10))
    plt.subplot(311)
    plt.plot(signal)
    plt.plot(jp_d, signal[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.title('Signal')
    
    plt.subplot(312)
    plt.plot(sta, label='sta')
    plt.plot(lta, label='lta')
    plt.plot(jp_d, sta[jp_d], 'ob')
    plt.plot(jp_d, lta[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.title('STA, LTA')
    
    plt.subplot(313)
#     detection[:nl] = np.nan
    plt.plot(detection)
    plt.plot(jp_d, detection[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.title('abs(diff(sta/lta))')
    
def debug_detection_mer(signal, ns, threshhold=.3):
    
    
    detection, (mer_window_left, mer_window_right, d) = detection_mer(signal, ns)
    detection /= detection.max()
    d /= d.max()
    if detection.max() < threshhold:
        threshhold = detection.max()
        
    jp_d = np.where(detection>=threshhold)[0][0]
    plt.figure(figsize=(10,10))
    plt.subplot(311)
    plt.plot(signal)
    plt.plot(jp_d, signal[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.legend(loc=2)
    plt.title('Signal')
    
    plt.subplot(312)
    plt.plot(mer_window_left, label='left')
    plt.plot(mer_window_right, label='right')
    plt.plot(jp_d, mer_window_left[jp_d], 'ob')
    plt.plot(jp_d, mer_window_right[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.legend(loc=2)
    plt.title('MER left, right')
    
    plt.subplot(313)
#     detection[:nl] = np.nan
    plt.plot(d, label='right/left')
    plt.plot(detection, label='detection')
    plt.plot(jp_d, detection[jp_d], 'ob')
    plt.plot(jp_d, d[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.title('(abs(s)*(right/left))^3')

def debug_detection_em(signal, ns, threshhold=.3):
    

    detection, (h, h_log) = detection_em(signal, ns)
    detection /= detection.max()
    h /= h.max()
    h_log /= h_log.max()
    if detection.max() < threshhold:
        threshhold = detection.max()
        
    jp_d = np.where(detection>=threshhold)[0][0]
    plt.figure(figsize=(10,10))
    plt.subplot(311)
    plt.plot(signal)
    plt.plot(jp_d, signal[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.legend(loc=2)
    plt.title('Signal')
    
    plt.subplot(312)
    plt.plot(h, label='h')
    plt.plot(h_log, label='h_log10')
    plt.plot(jp_d, h[jp_d], 'ob')
    plt.plot(jp_d, h_log[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.title('H h, h_log10')
    
    plt.subplot(313)
#     detection[:nl] = np.nan
    plt.plot(detection, label='detection')
    plt.plot(jp_d, detection[jp_d], 'ob')
    plt.xlim([0, len(signal)])
    plt.title('detection')
    
def classic_picks(traces):
    ntr = traces.shape[0]
    picks_mer = np.zeros(ntr)
    picks_sta_lta = np.zeros(ntr)
    picks_em = np.zeros(ntr)
    for i in tqdm(range(ntr)):
        detection_mer, _ = detection_mer(traces[i], 50)
        picks_mer[i] = get_pick(detection_mer, .3)

        detection_sta_lta, _ = detection_sta_lta(traces[i], 30, 150)
        picks_sta_lta[i] = get_pick(detection_sta_lta, .3)

        detection_em, _ = detection_em(traces[i], 40)
        picks_em[i] = get_pick(detection_em, .6)
    return picks_mer, picks_sta_lta, picks_em