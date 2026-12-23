import keras
from keras.layers import Conv1D, MaxPooling1D, UpSampling1D, GlobalAveragePooling1D, GlobalMaxPooling1D
from keras.layers import Input, Dense, Flatten, Reshape, Permute, BatchNormalization, Dropout, Concatenate
from keras.models import Model
from keras.optimizers import RMSprop
import keras.backend as K
from keras.layers import Lambda
from keras.layers.advanced_activations import LeakyReLU
from keras.losses import binary_crossentropy, sparse_categorical_crossentropy

import pylab as plt
from IPython.display import clear_output
import numpy as np

from  itertools import product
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
        

def encoder_block(layer, filters, kernel_size, activation,
               dropout, batch_norm):
    
    x = Conv1D(filters, kernel_size=kernel_size, 
               activation=activation, padding='same')(layer)
    x = BatchNormalization()(x) if batch_norm else x
    x = Dropout(dropout)(x) if dropout else x
    x = MaxPooling1D(2)(x)
    
    return x

def decoder_block(layer, filters, kernel_size, activation,
                  dropout, batch_norm):
    
    x = Conv1D(filters, kernel_size=kernel_size, 
               activation=activation, padding='same')(layer)
    x = BatchNormalization()(x) if batch_norm else x
    x = Dropout(dropout)(x) if dropout else x
    x = UpSampling1D(2)(x)
    
    return x #Concatenate()([layer, x])


def MAec(y, shape=(None), depth=3, filters=32, 
         kernel_size=32, channels=3, activation='relu', dropout=.5, batch_norm=True,
        mapper_weight=.7, zero_weignt=.5):
    
    n_cl = np.int32(len(np.unique(y)))
    
    input_img = Input(shape=(shape, channels))
    input_encoded = Input(shape=(shape, 1))

    
    x = input_img
    for i in range(depth):
        x = encoder_block(x, filters, kernel_size, activation,
               dropout, batch_norm)
    
    
    encoded = Conv1D(1, kernel_size=kernel_size, 
                     activation='relu', padding='same')(x)

    
    x = input_encoded
    for i in range(depth):
        x = decoder_block(x, filters, kernel_size, activation,
               dropout, batch_norm)
    
    maped = Conv1D(n_cl, kernel_size, activation='sigmoid', padding='same')(x)
    decoded = Conv1D(channels, kernel_size, activation='linear', padding='same')(x)
    
    encoder = Model(input_img, encoded, name="encoder")
    mapper = Model(input_encoded, maped, name="mapper")
    decoder = Model(input_encoded, decoded, name="decoder")
    
    output = [mapper(encoder(input_img)), decoder(encoder(input_img))]
    autoencoder = Model(input_img, output, name="autoencoder")
    
    optimizer = RMSprop(lr=.0001)
    #optimizer = 'adam'
    #loss=['categorical_crossentropy', 'mean_squared_error']
    weight = np.squeeze(np.ones((n_cl, 1)))
    weight[0] = zero_weignt
    loss=[weighted_categorical_crossentropy(weight), 'mean_squared_error']
    autoencoder.compile(optimizer=optimizer, loss_weights={'decoder': 1, 'mapper': mapper_weight},
                        loss=loss, metrics=['accuracy', 'mean_squared_error'])
    return autoencoder

def w_categorical_crossentropy(weights):
    def loss(y_true, y_pred):
        nb_cl = len(weights)
        final_mask = K.zeros_like(y_pred[:, 0])
        y_pred_max = K.max(y_pred, axis=1, keepdims=True)
        y_pred_max_mat = K.equal(y_pred, y_pred_max)
        for c_p, c_t in product(range(nb_cl), range(nb_cl)):
            final_mask += (weights[c_t, c_p] * y_pred_max_mat[:, c_p] * y_true[:, c_t])
        return K.categorical_crossentropy(y_pred, y_true) * final_mask
    return loss


def weighted_categorical_crossentropy(weights):
    """
    A weighted version of keras.objectives.categorical_crossentropy
    
    Variables:
        weights: numpy array of shape (C,) where C is the number of classes
    
    Usage:
        weights = np.array([0.5,2,10]) # Class one at 0.5, class 2 twice the normal weights, class 3 10x.
        loss = weighted_categorical_crossentropy(weights)
        model.compile(loss=loss,optimizer='adam')
    """
    
    weights = K.variable(weights)
        
    def loss(y_true, y_pred):
        # scale predictions so that the class probas of each sample sum to 1
        y_pred /= K.sum(y_pred, axis=-1, keepdims=True)
        # clip to prevent NaN's and Inf's
        y_pred = K.clip(y_pred, K.epsilon(), 1 - K.epsilon())
        # calc
        loss = y_true * K.log(y_pred) * weights
        loss = -K.sum(loss, -1)
        return loss
    
    return loss
