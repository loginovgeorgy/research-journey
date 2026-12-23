import pickle
import numpy as np
from itertools import product

import matplotlib.pyplot as plt
from scipy.io import savemat as sio

def shifted(img, dw):
    dwa = np.abs(dw)
    img_m = img.copy()
    if dw < 0:
        img_m = img_m[::-1]
    ins = np.empty((dwa, img_m.shape[1]))
    ins.fill(img_m[0, 0])
    img_m = np.concatenate((ins, img_m[:-dwa]))
    if dw < 0:
        img_m = img_m[::-1]
    return img_m

def get_model(n_layers=5, delta=None, offset=None, alpha=None, NX=300, NY=300, length=None):
    
    def get_mask(y, x):
        return x < offset - y * ctg
    
    if not delta:
        delta = np.random.randint(10, 40, 1)
        
    if not offset:
        offset = np.random.randint(100, 200, 1)
        
    if not alpha:
        alpha = np.random.randint(40, 120, 1)
        
    widths = np.random.randint(50, 100, size=n_layers)
    vels = np.random.randint(2000, 4000, size=n_layers)
    vels.sort()
    
    layers = [{'width': int(widths[i]), 'velocity': int(vels[i])} for i in range(n_layers)]
    
    # Origin
    width = sum([l['width'] for l in layers])
    print(width)
    if length is None:
        length = width
    vmodel_good = np.empty((0, length))
    for l in layers:
        tmp_arr = np.empty((l['width'], length))
        tmp_arr.fill(l['velocity'])
        vmodel_good = np.concatenate((vmodel_good, tmp_arr))
    
    # Mask
    alp_rad = alpha * np.pi / 180
    ctg = 1 / np.tan(alp_rad)
    mask = np.fromfunction(get_mask, (width, length))
    
    # Shift
    dw = int(delta * np.sin(alp_rad))
    vmodel = shifted(vmodel_good, dw)
    vmodel[mask] = vmodel_good[mask]
    
    # Edge
    edge = np.diff(mask)
    edge = np.insert(edge, 0, edge[:, 0], axis=-1)
    
    #vmodel, edge = vmodel[:NY, :NX], edge[:NY, :NX]
    
    properties = {
        'delta': int(delta), 
        'offset': int(offset), 
        'alpha': int(alpha), 
        'layers': layers, 
        'nx': int(NX), 
        'ny': int(NY),
    }
    return {'vp': vmodel, 'edge': edge, 'properties': properties}

def plot_model(model):
    fig, ax = plt.subplots(nrows=1, ncols=2)  # create figure & 1 axis
    ax[0].imshow(model['vp'], cmap='jet', interpolation='nearest')
    ax[1].imshow(model['edge'], cmap='gray')
    plt.show()
    
def save_model(model, filename):
    with open(filename, 'wb') as handle:
        pickle.dump(model, handle, protocol=2)
        
def load_model(filename):
    with open(filename, 'rb') as handle:
        model = pickle.load(handle)
    return model