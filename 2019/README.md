# 2019: Deep learning on seismic and well data

## Results

- First-break detection for real seismic data with CNN (EAGE London 2019): 4.5M traces, error within 3 samples for 95% of picks
- Comparison of CNNs for fault detection (EAGE London 2019, F3 cube; A. Lapteva first author): F1 0.68 on the fault class for the model preferred visually, 0.75 for the highest-scoring one
- Neural network for travel-time approximation (EAGE London 2019)
- Automatic detection of geoelectric boundaries with CNN (Russian Geology and Geophysics)

## Talks

- [Convolutional neural networks for first-break detection](geoeurasia-first-break/) - GeoEurasia, Moscow, February 2019
- [Applying convolutional neural networks to real 3D seismic data](geosiberia-first-break/) - GeoSiberia, Novosibirsk, 2019
- [First-break detection with convolutional neural networks](eage-2019-first-break/) - EAGE Annual Conference, London, 2019

## Code

- [first-break-picking](first-break-picking/): CNN first-break picking (EAGE London 2019). [Figures](first-break-picking/figures/). [Runnable version](first-break-picking/deploy/).
- [travel-time-approximation](travel-time-approximation/): Neural-network approximation of travel-time tables (EAGE London 2019). [Figures](travel-time-approximation/figures/). [Runnable version](travel-time-approximation/deploy/).
- [fault-detection](fault-detection/): CNN fault detection on the public F3 (Netherlands) dataset (EAGE London 2019). [Runnable version](fault-detection/deploy/). [Figures](fault-detection/figures/).
- [winter-school-autoencoders](winter-school-autoencoders/): Autoencoder experiments on fault segmentation. [Figures](winter-school-autoencoders/figures/). [Runnable version](winter-school-autoencoders/deploy/).
- [well-log-cnn](well-log-cnn/): CNN detection of geoelectric boundaries in well logs. [Figures](well-log-cnn/figures/). [Runnable version](well-log-cnn/deploy/).
