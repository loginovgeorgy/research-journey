
% f0 - original func
% f1 - analitic derivative of f0
% f2 - numercal derivative of f0
% f3 - Fourier derivative of f0

clear variables;close all
NN = 40;
x = (-NN/2:NN/2-1)/NN;
dx = x(2)-x(1);

wn = 1/2/dx; % Nyquist
w = linspace(-wn,wn,NN);

%%%% calculate f0 - original func
% f0 = 10*x.^2;
freq = 200;
% f0 = sin(2*pi*freq*x);
am=1;omega=10;decay=100;
alf = -.10;
s = real(exp(alf*x.^2-decay*x.^2 + omega*2*pi*1i*x));

%%%% calculate f1 - analitic derivative of f0
% f1 = 2*(x.^1);
% f1 = 2*pi*freq*cos(2*pi*freq*x);
sda = real(exp(alf*x.^2-decay*x.^2 + omega*2*pi*1i*x).*(2*1i*omega*pi + 2*alf*x - 2*decay*x));

%%%% calculate f2 - numercal derivative of f0
% f2 = gradient(f0,dx);xnum = x;
sdt = diff(s)/dx; xnum = x(1:length(sdt))+dx/2;
% f2 = (f0(2:end)-f0(1:end-1))/dx;

%%%% calculate f3 - Fourier derivative of f0
CONSTANT = 2*pi;
% f3 = fftshift(fft(ifftshift(f0))); f3 = 1i*w.*f3;
% f3 = 2*pi*real(ifftshift(ifft(ifftshift(f3))));

sdf = real(CONSTANT*ifft(fft(s).*fftshift(w)*1i));

% figure(1);
% plot(x,f0,'k');hold on;         % - analitic derivative of f0
figure(2);
plot(x,sda,'k');hold on;         % - analitic derivative of f0
plot(xnum,sdt,'r');              % - numercal derivative of f0
plot(x,sdf,'b')                  % - Fourier derivative of f0
legend('analitic','numercal','Fourier')
plot(x,ones(size(x)),'-ok')

%%
sf = real(ifft(fft(sda)./(fftshift(w)*1i)))/CONSTANT;
st = cumtrapz(sdt)*dx;
figure;
plot(s);hold on
plot(sf)
plot(st)
