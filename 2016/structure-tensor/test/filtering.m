clear variables;close all;
load('Stacks_2517.mat');
trace = reshape(Stack_ST(:,36),[],1);

spec = fftshift(fft(ifftshift(trace)));
% 
% 
% 
ns = length(trace);
dt = .002;
nf = 1/2/dt;
om = linspace(-nf,nf,ns);
dom = om(2)-om(1);

b = [5 30 40 50];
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
subplot(311)
plot(trace)
subplot(312)
plot(om,abs(spec)./max(abs(spec)));hold on;
plot(om,ffilt)
subplot(313)
plot(trace2)

% sampleWindow12 = 6;
% stack = trace;
% tmp = zeros(size(stack, 1), 1);
% for i = sampleWindow12 + 1 : size(stack, 1) - sampleWindow12
%     tmp(i - sampleWindow12) = ...
%         (sum(abs(stack(i - sampleWindow12 : i + sampleWindow12)).^2));
% end;
% plot(tmp)
% hold on;
% 
% Filter = ones(13,1);
% tmp2 = circshift(filter(Filter,1, abs(stack).^2),-12);
% % tmp2 = filter(Filter,1, circshift(abs(stack).^2,-12));
% % tmp2(end-6+1:end,:) = 0;
% % tmp2(1:6,:) = 0;
% plot(tmp2)