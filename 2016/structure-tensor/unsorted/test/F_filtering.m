function trace2 = F_filtering(trace,dt)

spec = fftshift(fft(ifftshift(trace)));
ns = length(trace);
dom = 1/((ns-1)*dt);

% b = [1 2 30 58];
b = [5 20 40 50];
b = round(b/dom)+1;

ffilt = zeros(round(ns/2),1);
ffilt(b(1):b(2)) = reshape(linspace(0,1,length(b(1):b(2))),[],1);
ffilt(b(2):b(3)) = ones(length(b(2):b(3)),1);
ffilt(b(3):b(4)) = reshape(linspace(1,0,length(b(3):b(4))),[],1);

wsize = length(b(2):b(3));
% sigma = 40;
sigma = wsize/sqrt(-2*log(.2));
x = linspace(-wsize / 2, wsize / 2, wsize);
gaussFilter = exp(-x .^ 2 / (2 * sigma ^ 2));
gaussFilter = gaussFilter / max (gaussFilter);

% ffilt = circshift(filter(gaussFilter,1, ffilt),-round(wsize/2));
% ffilt = ffilt / max (ffilt);

if 2*round(ns/2) == ns
    ffilt = [flipud(ffilt); ffilt];
else
    ffilt = [flipud(ffilt); 0 ;ffilt];
end
ffilt = repmat(ffilt,1,size(trace,2));
trace2 = real(ifftshift(ifft(ifftshift(ffilt.*spec))));

end