from keras.layers import Conv1D, MaxPooling1D, UpSampling1D, GlobalAveragePooling1D, GlobalMaxPooling1D
from keras.layers import Input, Dense, Flatten, Reshape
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

import keras
class PlotLosses(keras.callbacks.Callback):
    def on_train_begin(self, logs={}):
        self.i = 0
        self.x = []
        self.losses = []
        self.val_losses = []
        
        self.fig = plt.figure()
        
        self.logs = []

    def on_epoch_end(self, epoch, logs={}):
        
        self.logs.append(logs)
        self.x.append(self.i)
        self.losses.append(logs.get('loss'))
        self.val_losses.append(logs.get('val_loss'))
        self.i += 1
        
        clear_output(wait=True)
        plt.plot(self.x, self.losses, label="loss")
        plt.plot(self.x, self.val_losses, label="val_loss")
        plt.legend()
        plt.show();

def signals_dashboard(*args, n=10):
    plt.figure(figsize=(10*len(args), 10))
    for i, x in enumerate(args):
        ax = plt.subplot(1, len(args),  i + 1)
        for j, s in enumerate(np.squeeze(x)):
            s = s / np.abs(s).max()/2
            ax.plot(s + j, 'k')
            if j > n:
                break
    plt.show()

def create_deep_conv_ae():
    input_img = Input(shape=(None, 1))
    x = Conv1D(8, kernel_size=32, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=4, padding='same')(x)

    # x = Conv1D(32, kernel_size=32, activation='relu', padding='same')(x)
    # x = MaxPooling1D(pool_size=2, padding='same')(x)
    encoded = Conv1D(1, kernel_size=32, activation='relu', padding='same')(x)


    input_encoded = Input(shape=(None, 1))
    x = Conv1D(8, kernel_size=32, activation='relu', padding='same')(input_encoded)
    x = UpSampling1D(4)(x)
    # x = Conv1D(32, kernel_size=32, activation='relu', padding='same')(x)
    # x = UpSampling1D(2)(x)
    decoded = Conv1D(1, 32, activation='linear', padding='same')(x)

    # Модели
    encoder = Model(input_img, encoded, name="encoder")
    decoder = Model(input_encoded, decoded, name="decoder")
    autoencoder = Model(input_img, decoder(encoder(input_img)), name="autoencoder")
    return encoder, decoder, autoencoder


def conv1d_ae():
    c_encoder, c_decoder, c_autoencoder = create_deep_conv_ae()
    c_autoencoder.compile(optimizer='adam', loss='mean_squared_error')
    return c_encoder, c_decoder, c_autoencoder


def create_denoising_model(autoencoder, batch_size):
    def add_noise(x):
        noise_factor = 0.4
        x = x + K.random_normal(x.get_shape(), 0, noise_factor)
        x = K.clip(x, -1., 1.)
        return x

    input_img  = Input(batch_shape=(batch_size, 128,  1))
    noised_img = Lambda(add_noise)(input_img)

    noiser = Model(input_img, noised_img, name="noiser")
    denoiser_model = Model(input_img, autoencoder(noiser(input_img)), name="denoiser")
    return noiser, denoiser_model

def conv1d_denoiser(c_autoencoder, batch_size=64):
    c_noiser, c_denoiser = create_denoising_model(c_autoencoder, batch_size)
    c_denoiser.compile(optimizer='adam', loss='mean_squared_error')
    return c_noiser, c_denoiser

def dense_peaking_linear():
    # Размерность кодированного представления
    encoding_dim = 512

    # Энкодер
    input_img = Input((encoding_dim, 1))
    x = UpSampling1D(4)(input_img)

    flat_img = Flatten()(input_img)
    x = Dense(2048, activation=LeakyReLU())(flat_img)
    x = Dense(1024, activation=LeakyReLU())(x)
    # x = Dense(encoding_dim, activation='relu')(x)
    peak = Dense(1, activation='linear')(x)
    
    peaker = Model(input_img, peak, name="peaker")
    peaker.compile(optimizer='adam', loss='mean_squared_error')
    return peaker

def dense_peaking_log():
    # Размерность кодированного представления
    encoding_dim = 512

    # Энкодер
    input_img = Input((512, 1))
    # x = UpSampling1D(4)(input_img)
    input_img = Flatten()(input_img)
    x = input_img
    x = Dense(512, activation='relu')(x)
    x = Dense(512, activation='relu')(x)
    peak = Dense(512, activation='sigmoid')(x)
    
    peaker = Model(input_img, peak, name="peaker")
    peaker.compile(optimizer='adam', loss='sparse_categorical_crossentropy')
    return peaker

def create_peaking_ae_log():
    # Размерность кодированного представления
    encoding_dim = 512

    # Энкодер
    input_img = Input((encoding_dim, 1))
    x = UpSampling1D(4)(input_img)

    # x = Conv1D(4, kernel_size=16, activation='relu', padding='same')(input_img)
    x = Flatten()(x)
    # x = Dense(2048, activation=LeakyReLU())(x)
    x = Dense(2048, activation='relu')(x)
    peak = Dense(2048, activation='softmax')(x)
    
    peaker = Model(input_img, peak, name="peaker")
    peaker.compile(optimizer='adam', loss='sparse_categorical_crossentropy')
    return peaker

def create_peaker():
    input_img = Input(shape=(128, 1))
    x = Conv1D(16, kernel_size=16, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    x = Conv1D(16, kernel_size=16, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    x = Flatten()(x)
    x = Dense(1024, activation='relu')(x)
#     x = Dense(512, activation='relu')(x)
    peak = Dense(512, activation='softmax')(x)
    peaker = Model(input_img, peak, name="peaker")
    peaker.compile(optimizer='adam', loss='mean_squared_error')
    return peaker


def uplogic_peaker():
    # Размерность кодированного представления
    encoding_dim = 512

    # Энкодер
    input_img = Input((encoding_dim, 1))
    # x = UpSampling1D(4)(input_img)

    x = Conv1D(16, kernel_size=16, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    x = Conv1D(16, kernel_size=16, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    x = Flatten()(x)
#     x = Dense(512, activation='relu')(x)
    peak = Dense(2048, activation='sigmoid')(x)
    peaker = Model(input_img, peak, name="peaker")
    peaker.compile(optimizer='adam', loss='sparse_categorical_crossentropy')
    return peaker

def uplogic_peaker_both():
    # Размерность кодированного представления
    encoding_dim = 512

    # Энкодер
    input_img = Input((encoding_dim, 1))
    # x = UpSampling1D(4)(input_img)

    x = Conv1D(16, kernel_size=16, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    x = Conv1D(16, kernel_size=16, activation='relu', padding='same')(input_img)
    x = MaxPooling1D(pool_size=2, padding='same')(x)
    x = Flatten()(x)
#     x = Dense(512, activation='relu')(x)
    peak = Dense(2048, activation='sigmoid')(x)
    peaker = Model(input_img, peak, name="peaker")
    peaker.compile(optimizer='adam', loss='sparse_categorical_crossentropy')
    return peaker