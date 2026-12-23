import pickle
import pylab as plt
from IPython.display import clear_output
import numpy as np
import scipy.io as sio
import pandas as pd
import numpy as np
import scipy.io as sio
import os
from sklearn.model_selection import train_test_split


        
def forward_fourier(x, axis=1):        
    x = np.fft.ifftshift(x, axes=axis)
    x = np.fft.fft(x, axis=axis)
    x = np.fft.fftshift(x, axes=axis)
    return x


def inverse_fourier(x, axis=1):
    x = np.fft.ifftshift(x, axes=axis)
    x = np.fft.ifft(x, axis=axis)
    x = np.fft.ifftshift(x, axes=axis)
    return np.real(x)


def band_pass(x, b, dt, axis=1):
    ns = x.shape[axis]
    
    ft = build_filter(b, ns, dt)
    z = forward_fourier(x, axis)
    x = inverse_fourier(z*ft, axis)
    return x


def build_filter(b, ns, dt): 
    b = np.array(b)
    
    do = 1/((ns-1)*dt)
    nw = np.int32(np.floor(ns/2)+1)

    bj = np.int32(np.floor(b/do)+1)
    bj[bj>nw] = nw;
    bj[bj<0] = 0;

    n1 = bj[1] - bj[0]
    n2 = bj[3] - bj[2]
    
    ft = np.zeros((nw,1))

    ft[bj[0]:bj[1]:1, 0] = np.linspace(0, 1, n1)
    ft[bj[2]:bj[3]:1, 0] = np.linspace(1, 0, n2)
    ft[bj[1]:bj[2]] = 1
    
    if np.mod(ns, 2) == 0:
        ftr = ft[1:-1]
    else:
        ftr = ft[1:]
    ft = np.vstack((ft[-1::-1], ftr))
    return ft


def read_events(file):  
    b_filter = [5, 50, 300, 500]
    dt = .25/1000
    
    with open(file, 'rb') as handle:
        events = pickle.load(handle)
        
    traces = [] 
    mask = []
    for sd, ms in zip(events['traces'], events['mask']):
        for x, m in zip(sd, ms):
#             x = keras.utils.normalize(x, axis=1, order=2)
            x = x /np.abs(x).max(axis=0, keepdims=True)
            traces.append(x)
            mask.append(m)
            
    traces = np.array(traces)
    mask = np.array(mask)
    peaks = np.array(events['peaks'])
    
    peaks = peaks.reshape((-1,3))
    peaks[peaks<0] = 0
    mask = np.expand_dims(mask, axis=-1)
    tracesf = band_pass(traces, b_filter, dt, axis=1)
#     traces = keras.utils.normalize(traces, axis=1, order=1)
#     traces = traces /np.abs(traces).max(axis=2, keepdims=True)
#     traces = band_pass(traces, b_filter, dt)
    
    
    return tracesf, traces, mask, peaks

def plot_3c_data(rec, ax, j):
    col = {0: 'r', 1: 'g', 2: 'b', 3: 'k', 4: 'm'}
    for i in range(rec.shape[-1]):
        tr = rec[:, i]
        tr = tr - tr.mean()
        tr = tr / (np.abs(rec).max() +2e-15)/2
        ax.plot(tr + j, col[i])

        
def plot_peaks(axs, mask, n):
    col = {0: 'r', 1: 'g', 2: 'b', 3: 'k', 4: 'm'}
    if len(mask.shape) < 2:
        mask = np.expand_dims(mask, axis=-1)
    for ax in axs:
        for i in range(mask.shape[-1]):
            for jrec in range(mask.shape[0]):
                ax.plot(mask[jrec, i] * np.array([1,1]), jrec + np.array([-.3, .3]), color=col[i])
                
                if jrec > n:
                    break
    

def signals_dashboard(*args, n=10, mask=None, **kwargs):
    f, axs = plt.subplots(1, len(args), figsize=(10*(len(args)+1), 10))
    
        
    for i, x in enumerate(args):
        if len(x.shape) < 3:
            x = np.expand_dims(x, axis=-1)
        
        for jrec in range(x.shape[0]):
            rec = x[jrec]
            plot_3c_data(rec, axs[i], jrec)
            

            if jrec > n:
                break
        axs[i].set_xlim([0, len(rec)])
    if np.any(mask):
        plot_peaks(axs, mask, n)
        
    plt.show()