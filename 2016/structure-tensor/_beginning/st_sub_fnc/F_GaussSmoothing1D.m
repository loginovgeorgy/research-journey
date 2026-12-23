function DataOut = F_GaussSmoothing1D(DataIn,sigma)
if sigma == 0 || isnan(sigma)
    DataOut = DataIn;
else
wsize = round(sigma*sqrt(-2*log(.2)));
x = linspace(-wsize / 2, wsize / 2, wsize);
gaussFilter = exp(-x .^ 2 / (2 * sigma ^ 2));
gaussFilter = gaussFilter / max (gaussFilter); % normalize

DataOut = circshift(filter(gaussFilter,1, DataIn),-round(wsize/2));
% DataOut = circshift(filter(ones(1,sigma),1, DataIn),-round(wsize/2));
DataOut(end-round(wsize/2)+1:end,:) = 0;

end