from numpy import convolve
import numpy as np
def moving_average_left(x, wl, fl=None):
    x = np.squeeze(x)
    ns = len(x)
    if not fl:
        fl = np.ones(wl)/wl
        
    a_left = convolve(x[::-1], fl, mode='full')[::-1]
    a_left = a_left[:ns]
    
    return a_left

def moving_average_right(x, wr, fr=None):
    x = np.squeeze(x)
    ns = len(x)
    
    if not fr:
        fr = np.ones(wr)/wr
   
    a_right = convolve(x, fr, mode='full')
    a_right = a_right[wr-1:]
    
    return a_right

def moving_average_center(x, w, f=None):
    x = np.squeeze(x)
    ns = len(x)
    
    if not f:
        f = np.ones(w)/w
   
    a_right = convolve(x, fr, mode='same')
    
    return a_right

def stalta(x, sw, lw):
    x = np.squeeze(x)
    short = moving_average_left(x**2, sw)
    long = moving_average_left(x**2, lw)
    det = short/(long + 1e-16)
    det = np.abs(np.gradient(det))
    return det

def mer(x, w):
    x = np.squeeze(x)
    left = moving_average_left(x**2, w)
    right = moving_average_right(x**2, w)
    right[-1:-w:-1] = 1e-16
    left[:w] = 1e-16
    det = right/(left + 1e-16)
    det[:w] = 1
    det[-1:-w:-1] = 1
    det = (np.abs(x) * det)**3
    return det