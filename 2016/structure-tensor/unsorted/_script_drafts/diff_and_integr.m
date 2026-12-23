
% so - original func
% sa - analitic derivative of so
% sdt - numercal derivative of so
% sdf - Fourier derivative of so

% sit - numercal integrate of sa
% sif - Fourier integrate of sa

clear variables;close all
NN = 40;
x = (-NN/2:NN/2-1)/NN;
dx = x(2)-x(1);

wn = 1/2/dx; % Nyquist
w = linspace(-wn,wn,NN);

%%%% calculate s0 - original func

am=1;omega=10;decay=100;alf = -.1;

so = real(exp(alf*x.^2-decay*x.^2 + omega*2*pi*1i*x));

%%%% calculate sa - analitic derivative
sda = real(exp(alf*x.^2-decay*x.^2 + omega*2*pi*1i*x).*(2*1i*omega*pi + 2*alf*x - 2*decay*x));

%%%% calculate sdt - numercal derivative of so
sdt = diff(so)/dx; xnum = x(1:length(sdt))+dx/2;

%%%% calculate sdf - Fourier derivative of so
CONSTANT = 2*pi;
sdf = real(CONSTANT*ifft(fft(so).*fftshift(w)*1i));

figure(2);
plot(x,sda,'k');hold on;         % - analitic derivative of so
plot(xnum,sdt,'r');              % - numercal derivative of so
plot(x,sdf,'b')                  % - Fourier derivative of so
legend('analitic','numercal','Fourier')
plot(x,ones(size(x)),'-ok')

%%
figure(2);
sif = real(ifft(fft(sda)./(fftshift(w)*1i)))/CONSTANT;
sit = cumtrapz(sda)*dx;
figure;
plot(x, so, 'k');hold on
plot(x, sit, 'r')
plot(x, sif, 'b')
legend('analitic','numercal','Fourier')