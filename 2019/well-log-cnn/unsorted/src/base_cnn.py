from keras.layers import Conv1D, MaxPooling1D, UpSampling1D, GlobalAveragePooling1D, GlobalMaxPooling1D, AveragePooling1D
from keras.layers import Input, Dense, Flatten, Reshape, Permute, BatchNormalization, Dropout, Concatenate
from keras.optimizers import RMSprop, Adam
from keras.models import model_from_json, Model
from keras import backend as K
import keras
from keras.losses import binary_crossentropy, sparse_categorical_crossentropy
from itertools import product

from matplotlib import pyplot as plt
from IPython.display import clear_output
from keras.layers.advanced_activations import LeakyReLU
import numpy as np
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


def f1(y_true, y_pred):
    def recall(y_true, y_pred):
        """Recall metric.

        Only computes a batch-wise average of recall.

        Computes the recall, a metric for multi-label classification of
        how many relevant items are selected.
        """
        true_positives = K.sum(K.round(K.clip(y_true * y_pred, 0, 1)))
        possible_positives = K.sum(K.round(K.clip(y_true, 0, 1)))
        recall = true_positives / (possible_positives + K.epsilon())
        return recall

    def precision(y_true, y_pred):
        """Precision metric.

        Only computes a batch-wise average of precision.

        Computes the precision, a metric for multi-label classification of
        how many selected items are relevant.
        """
        true_positives = K.sum(K.round(K.clip(y_true * y_pred, 0, 1)))
        predicted_positives = K.sum(K.round(K.clip(y_pred, 0, 1)))
        precision = true_positives / (predicted_positives + K.epsilon())
        return precision
    precision = precision(y_true, y_pred)
    recall = recall(y_true, y_pred)
    return 2*((precision*recall)/(precision+recall+K.epsilon()))

def weighted_categorical_crossentropy2(weights):
    def loss(y_true, y_pred):
        nb_cl = len(weights)
        final_mask = keras.backend.zeros_like(y_pred[:, 0])
        y_pred_max = keras.backend.max(y_pred, axis=1, keepdims=True)
        y_pred_max_mat = keras.backend.equal(y_pred, y_pred_max)
        for c_p, c_t in product(range(nb_cl), range(nb_cl)):
            final_mask += (weights[c_t, c_p] * y_pred_max_mat[:, c_p] * y_true[:, c_t])
        return keras.backend.categorical_crossentropy(y_pred, y_true) * final_mask

    return loss


def weighted_binary_crossentropy(zero_weight):
    # def f(y_true, y_pred):
    #     return mean(binary_crossentropy(y_true, y_pred), axis=-1)
    # return f
    one_weight = 1 - zero_weight

    def loss(y_true, y_pred):
        # Original binary crossentropy (see losses.py):
        # K.mean(K.binary_crossentropy(y_true, y_pred), axis=-1)

        # Calculate the binary crossentropy
        b_ce = binary_crossentropy(y_true, y_pred)

        # Apply the weights
        weight_tensor = y_true[..., 0] * one_weight + (1. - y_true[..., 0]) * zero_weight
        weighted_b_ce = weight_tensor * b_ce

        # Return the mean error
        return keras.backend.mean(weighted_b_ce)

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

    weights = keras.backend.variable(weights)

    def loss(y_true, y_pred):
        # scale predictions so that the class probas of each sample sum to 1
        y_pred /= keras.backend.sum(y_pred, axis=-1, keepdims=True)
        # clip to prevent NaN's and Inf's
        y_pred = keras.backend.clip(y_pred, keras.backend.epsilon(), 1 - keras.backend.epsilon())
        # calc
        loss = y_true * keras.backend.log(y_pred) * weights
        loss = -keras.backend.sum(loss, -1)
        return loss

    return loss

def encoder_block(layer, filters, kernel_size, activation,
                  dropout, batch_norm):
    x = Conv1D(filters, kernel_size=kernel_size,
               activation=activation, padding='same')(layer)
    x = BatchNormalization()(x) if batch_norm else x
    x = Dropout(dropout)(x) if dropout else x
    x = AveragePooling1D(2)(x)

    return x


def decoder_block(layer, filters, kernel_size, activation,
                  dropout, batch_norm):
    x = Conv1D(filters, kernel_size=kernel_size,
               activation=activation, padding='same')(layer)
    x = BatchNormalization()(x) if batch_norm else x
    x = Dropout(dropout)(x) if dropout else x
    x = UpSampling1D(2)(x)
    return x
    

def conv1d_block(layer, filters, kernel_size, activation,
                 dropout, batch_norm, pooling):
    
    x = Conv1D(filters, kernel_size=kernel_size,
               activation=activation, padding='same')(layer)
    x = BatchNormalization()(x) if batch_norm else x
    x = Dropout(dropout)(x) if dropout else x
    x = MaxPooling1D(pooling, padding='same', strides=1)(x) if pooling else x
    return x


def model_autoen(y, shape=(None), depth=3, filters=32,
                 kernel_size=32, channels=3, activation=None, dropout=.5, batch_norm=True,
                 mapper_weight=.7, zero_weignt=.5, lr=.0001):
    if not activation:
        activation = LeakyReLU()
    n_cl = np.int32(len(np.unique(y)))
    n_cl = 1
    input_img = Input(shape=(shape, channels))
    input_encoded = Input(shape=(shape, channels))

    x = input_img
    for i in range(depth):
        x = encoder_block(x, filters, kernel_size, activation,
                          dropout, batch_norm)

    encoded = Conv1D(channels, kernel_size=kernel_size,
                     activation=activation, padding='same')(x)

    x = encoded
    for i in range(depth):
        x = decoder_block(x, filters, kernel_size, activation,
                          dropout, batch_norm)

    maped = Conv1D(n_cl, kernel_size, activation='sigmoid', padding='same')(x)
    # decoded = Conv1D(channels, kernel_size, activation='linear', padding='same')(x)

    # encoder = Model(input_img, encoded, name="encoder")

    # mapper = Model(input_encoded, maped, name="mapper")
    # decoder = Model(input_encoded, decoded, name="decoder")

    # output = [mapper(encoder(input_img)), decoder(encoder(input_img))]
    autoencoder = Model(input_img, maped, name="autoencoder")

    optimizer = RMSprop(lr=lr)
    # optimizer = 'adam'
    # loss=['categorical_crossentropy', 'mean_squared_error']
    # weight = np.squeeze(np.ones((n_cl, 1)))
    # weight[0] = zero_weignt
    # if n_cl > 2:

    #     loss = [weighted_categorical_crossentropy(zero_weignt), 'mean_squared_error']
    # else:
    #     # loss=['binary_crossentropy', 'mean_squared_error']
    #     loss = [weighted_binary_crossentropy(zero_weignt), 'mean_squared_error']
    loss = [weighted_binary_crossentropy(zero_weignt)]
    autoencoder.compile(optimizer=optimizer,
                        loss='binary_crossentropy', metrics=['accuracy', 'mean_squared_error'])
    return autoencoder

def model_conv1d(y=None, shape=None, depth=4, filters=16,
                 kernel_size=16, channels=5, activation='relu', dropout=.5, batch_norm=True,
                 zero_weignt=.5, lr=.001):
    
    n_cl = 1#np.int32(len(np.unique(y)))

    input_img = Input(shape=(shape, channels))

    x = input_img
    for i in range(depth):
        x = conv1d_block(x, filters, kernel_size, activation,
                         dropout, batch_norm, 2)

    x = Conv1D(n_cl, kernel_size=kernel_size,
               activation='sigmoid', padding='same')(x)

    jconv = Model(input_img, x, name="conv_segm")

    optimizer = Adam(lr=lr)
    # optimizer = 'adam'
    if n_cl > 2:
        weight = np.squeeze(np.ones((n_cl, 1)))
        weight[0] = zero_weignt
        # loss=['categorical_crossentropy', 'mean_squared_error']
        loss = weighted_categorical_crossentropy(weight)
    else:
        loss = weighted_binary_crossentropy(zero_weignt)
        # loss='categorical_crossentropy'
    jconv.compile(optimizer=optimizer,
                  loss=weighted_binary_crossentropy(.2), metrics=[f1])

    return jconv