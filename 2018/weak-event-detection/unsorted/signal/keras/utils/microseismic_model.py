import pickle
with open('data/events.pickle', 'rb') as handle:
    events = pickle.load(handle)

traces = [] 
mask = []
for X, M in zip(events['x'], events['mask']):
    y = np.transpose(X, (1,0,2))
    for x, m in zip(y, M.T):
        traces.append(x/np.abs(x).max())
        mask.append(m)

traces = np.array(traces)
mask = np.array(mask)

traces0 = np.copy(traces)
mask0 = np.copy(mask)

(traces, x_test, mask, y_test) = train_test_split(traces, mask, test_size=0.33, random_state=42)


from keras.layers import Conv1D, MaxPooling1D, UpSampling1D, GlobalAveragePooling1D, GlobalMaxPooling1D
from keras.layers import Input, Dense, Flatten, Reshape, Permute
from keras.models import Model
import keras.backend as K
from keras.layers import Lambda
import pylab as plt
from IPython.display import clear_output
from keras.layers.advanced_activations import LeakyReLU
import pandas as pd
import numpy as np
import scipy.io as sio
import os

def m_deep_conv_ae():
    input_img = Input(shape=(None, 3))
    x = Conv1D(4, kernel_size=64, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)

    x = Conv1D(4, kernel_size=64, activation='relu', padding='same')(x)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    
#     x = Conv1D(32, kernel_size=32, activation='relu', padding='same')(x)
#     x = MaxPooling1D(pool_size=2, padding='same')(x)
    
    encoded = Conv1D(1, kernel_size=32, activation='relu', padding='same')(x)


    input_encoded = Input(shape=(None, 1))
    x = Conv1D(4, kernel_size=64, activation='relu', padding='same')(input_encoded)
    x = UpSampling1D(2)(x)
    
    x = Conv1D(4, kernel_size=64, activation='relu', padding='same')(x)
    x = UpSampling1D(2)(x)
    
#     x = Conv1D(32, kernel_size=32, activation='relu', padding='same')(x)
#     x = UpSampling1D(2)(x)
    maped = Conv1D(4, 64, activation='softmax', padding='same')(x)
    decoded = Conv1D(3, 64, activation='linear', padding='same')(x)

    # Модели
    encoder = Model(input_img, encoded, name="encoder")
    mapper = Model(input_encoded, maped, name="mapper")
    decoder = Model(input_encoded, decoded, name="decoder")
    autoencoder = Model(input_img, [mapper(encoder(input_img)), decoder(encoder(input_img))], name="autoencoder")
    
    autoencoder.compile(optimizer='adam', 
                        loss=['sparse_categorical_crossentropy', 'mean_squared_error'], 
                        metrics=['accuracy', 'mse'])
    return encoder, decoder, autoencoder


_, _, m_autoencoder = m_deep_conv_ae()
m_autoencoder.summary()

m_autoencoder.fit(traces,
                  [np.expand_dims(mask, axis=-1), traces],
                  epochs=64,
                  batch_size=32,
                  shuffle=True,
                  callbacks=[pltclb],
                  validation_split=.3)

pred = m_autoencoder.predict(traces)
maped = pred[0]
decoded = pred[1]

pred = m_autoencoder.predict(x_test)
maped_test = pred[0]
decoded_test = pred[1]

km.signals_dashboard(traces, decoded, maped[:,:,1], mask=(mask==1).argmax(axis=1), n=10)
km.signals_dashboard(traces, decoded, maped[:,:,2], mask=(mask==2).argmax(axis=1), n=10)
km.signals_dashboard(traces, decoded, maped[:,:,3], mask=(mask==3).argmax(axis=1), n=10)