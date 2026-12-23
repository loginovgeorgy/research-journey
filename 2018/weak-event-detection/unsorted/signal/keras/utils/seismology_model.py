
def seismology_model():
    input_img = Input(shape=(None, 1))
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
    
    maped = Conv1D(3, 64, activation='softmax', padding='same')(x)
    decoded = Conv1D(1, 64, activation='linear', padding='same')(x)

    # Модели
    encoder = Model(input_img, encoded, name="encoder")
    mapper = Model(input_encoded, maped, name="mapper")
    decoder = Model(input_encoded, decoded, name="decoder")
    autoencoder = Model(input_img, [mapper(encoder(input_img)), decoder(encoder(input_img))], name="autoencoder")
    
    autoencoder.compile(optimizer='adam', 
                        loss=['sparse_categorical_crossentropy', 'mean_squared_error'], 
                        metrics=['accuracy', 'mse'])
    return encoder, decoder, autoencoder

def predic_peak(c_autoencoder, x):
    pred = c_autoencoder.predict(x)
    maped = pred[0]
    decoded = pred[1]
    maped = maped.max(axis=2)
    maped = 1-maped
    maped[:,:300] = 0
    maped[:,1800:] = 0
    peaks = maped.argmax(axis=1)
    return maped, decoded, peaks

def seismology_fit():
	data_mat = sio.loadmat('data/ANNGorelyData.mat')
	x = data_mat['data']
	Ys = data_mat['tS']
	y_p = data_mat['tP']
	y_s = data_mat['tS']
	x = x[:2048].T
	Ys = 0*data_mat['tP'][:2048].T + 2*data_mat['tS'][:2048].T
	x = np.expand_dims(x, axis=-1)
	x = keras.utils.normalize(x, axis=-2, order=2)
	(x, x_test, y, y_test) = train_test_split(x, Ys, test_size=0.33, random_state=42)
	x = x / np.abs(x).max(axis=1, keepdims=True)

	km.signals_dashboard(x, y, n=50)

	y2 = []
	for _y in y:
	    j = _y.argmax()
	    t = np.copy(_y)
	    if j > 1:
	        t[j-10:j+10] = 1
	    y2.append(t)
	y2 = np.array(y2)
	# y2 = y2.T
	# y2[:100] = 0
	# y2 = y2.T
	km.signals_dashboard(x,y2, y)

	_, _, s_autoencoder = create_deep_conv_ae()

	s_autoencoder.fit(x,
                  [np.expand_dims(y2, axis=-1), x],
                  epochs=64,
                  batch_size=32,
                  shuffle=True,
                  callbacks=[pltclb],
                  validation_split=.3)

	maped, decoded, peaks = predic_peak(s_autoencoder, x)

	km.signals_dashboard(x,decoded, maped, n=4, mask=[y2.argmax(axis=1), peaks])

	# km.signals_dashboard(x, maped.argmax(axis=2), n=20, mask=y2.argmax(axis=1))