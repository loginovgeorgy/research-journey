function  YDataOut = SignalFilt(YDataIn,FilterFull)

ZDataIn = fftshift(fft(ifftshift(YDataIn)));
AData = reshape(abs(ZDataIn),1,[]);
TData = reshape(angle(ZDataIn),1,[]);

ZDataOut = AData.*exp(1i*TData).*FilterFull;
YDataOut = real(ifftshift(ifft(ifftshift(ZDataOut))));

end




