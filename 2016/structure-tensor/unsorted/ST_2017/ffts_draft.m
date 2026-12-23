% 08.05.2017
clear variables; close all

nx1 = 512;
dx1 = 1/2/500;
x1 = 0:dx1:(nx1-1)*dx1;
x2 = x1;
f1 = 200;
f2 = 3;
al1 = 10000;
al2 = 10000;
%%
Gauss2D = @(K,x1,x2,a1,a2) (1/(K*a1*a2))*exp(-(x1.^2/a1)-(x2.^2/a1));
tau = mean(x1(:))/2 + repmat(f2*(x1-mean(x1(:))/2)'.^2,1,nx1);
signal = @(x,t,f) (1-2*pi*pi*f*f*(x-t).^2).*exp(-pi*pi*f*f*(x-t).^2);
a = signal(repmat(x1,nx1,1),tau,f1);

[X1,X2] = meshgrid(x1, x2);
% a = sin(2*pi*f1*X1).*sin(2*pi*f2*X2);
% a = rand(nx1,nx1);
% a = Gauss2D(pi^(2/3),X1 - mean(X1(:)),X2 - mean(X2(:)),al1,al2);
b = dx1*fftshift(fft2(fftshift(a)));

jx1 = linspace(-1/(2*dx1),1/(2*dx1),nx1);
[jX1,jX2] = meshgrid(jx1, jx1);
G = Gauss2D(pi^(2/3),jX1,jX2,al1,al2);
G = G / max(abs(G(:)));
c = real(fftshift(ifft2(fftshift(b.*G))));
% jx1g = 

% subplot(211)
% plot(abs(b));
% subplot(212)
% plot(abs(b'));

subplot(131)
imagesc(x1,x2,a)
colormap(gray)
axis equal tight;

subplot(132)
imagesc(x1,x2,c)
colormap(gray)
axis equal tight;

subplot(133)
imagesc(jx1,jx1,dx1*abs(b))
colormap(gray)
axis equal tight;