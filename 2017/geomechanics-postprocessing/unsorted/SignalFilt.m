function  DataOut = SignalFilt(DataIn,FilterType,fb,dt)

Ns = size(DataIn,1);

if mod(Ns,2) == 0
    nw = Ns/2;
    add = 1;
else
    nw = floor(Ns/2);
    add = 0;
end

ZDataIn = fft(DataIn);

T = (Ns-1)*dt;
dw = 1/T;
xfpI = round(fb/dw)+1;

FilterHalf = zeros(nw,1);
switch FilterType
    case 'BandPass'
        FilterHalf(xfpI(1):xfpI(2)) = linspace(0,1,length(xfpI(1):xfpI(2)));
        FilterHalf(xfpI(2):xfpI(3)) = 1;
        FilterHalf(xfpI(3):xfpI(4)) = linspace(1,0,length(xfpI(3):xfpI(4)));
        
    case 'LowPass'
        FilterHalf(1:xfpI(1)) = 1;
        FilterHalf(xfpI(1):xfpI(2)) = linspace(1,0,length(xfpI(1):xfpI(2)));
        
    case 'HighPass'
        FilterHalf(xfpI(1):xfpI(2)) = linspace(0,1,length(xfpI(1):xfpI(2)));
        FilterHalf(xfpI(2):end) = 1;
end

FilterFull = [0;FilterHalf; FilterHalf((end-add):-1:1)];

DataOut = (ifft(ZDataIn.*repmat(...
    reshape(FilterFull,[],1),1,size(ZDataIn,2))));

DataOut = real(DataOut);
% YDataOut2 = real(ifftshift(ifft(ifftshift(...
%     fftshift(fft(ifftshift(YDataIn))).*repmat(reshape(FilterFullIn,[],1),1,size(YDataIn,2))...
%     ))));
end