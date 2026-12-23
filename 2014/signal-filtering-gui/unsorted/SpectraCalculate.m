function [ZDataHalf,ZData] = SpectraCalculate(YDataIn)

nw = length(YDataIn)/2;
if floor(nw) ~= nw
    nw = floor(nw)+1;
end

ZData = fftshift(fft(ifftshift(YDataIn)));
ZData = reshape(ZData,1,[]);
ZDataHalf = fliplr(ZData(1:nw));

end % of function Spectra