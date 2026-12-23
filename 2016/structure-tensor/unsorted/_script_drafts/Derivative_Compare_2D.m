clear variables;close all
%% MatLab Peaks Example
nx1 = 256;
nx2 = nx1;
[X1,X2,f] = peaks(nx1);

dx1 = X1(1,2) - X1(1,1);
dx2 = X2(2,1) - X2(1,1);

%% Paraboloid Example
% nx1 = 256;
% nx2 = nx1;
% [X1,X2] = meshgrid(1:nx1);
% f = X1.^2 + X2.^2;
% dx1 = X1(1,2) - X1(1,1);
% dx2 = X2(2,1) - X2(1,1);
% surf(X1,X2,f,'edgecolor','none')
% f1x1 = 2*X1;
% f1x2 = 2*X2;
%% Sinus Example without attenuation
% nx1 = 256;
% nx2 = nx1;
% x1 = (-nx1/2:nx1/2-1)/nx1;
% x2 = (-nx2/2:nx2/2-1)/nx2;
% 
% dx1 = x1(2)-x1(1);dx2 = x2(2)-x2(1);
% [X1,X2]=meshgrid(x1, x2);
% angles=15;am=1;f=0*X1;omega=5;decay=500;
% xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
% xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
% f=f+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
% f=f/abs(max(f(:)));

%% Sinus Example without attenuation
% nx1=256;
% nx2=256;
% x2 = linspace(0,1,nx2); 
% % x1 = 1:nx1;
% x1 = linspace(0,1,nx1); 
% f=zeros(nx2,nx1); % t, x
% for ii=1:nx1
%         f(:,ii)=sin(100*x2+0*x1(ii));
% end
% dx1 = x1(2)-x1(1);
% dx2 = x2(2)-x2(1);

%% Sinus Example 
% nx1=256;
% nx2=256;
% x2 = linspace(0,1,nx2); 
% % x1 = 1:nx1;
% x1 = linspace(0,1,nx1); 
% % f=zeros(nx2,nx1); % t, x
% freq = 1;
% tmp = reshape(sin(2*pi*freq*x2),[],1);
% f = repmat(tmp,1,nx1);
% 
% tmp = reshape(cos(2*pi*freq*x2),[],1);
% f1 = 2*pi*freq*repmat(tmp,1,nx1);
% 
% dx1 = x1(2)-x1(1);
% dx2 = x2(2)-x2(1);

%%%%%% Calculate tensor through Gradient
[dfdx1,dfdx2] = gradient(f,dx1,dx2);

T1(:,:,1,1) = (dfdx1.*dfdx1);
T1(:,:,2,2) = (dfdx2.*dfdx2);
T1(:,:,1,2) = (dfdx1.*dfdx2);
T1(:,:,2,1) = (dfdx2.*dfdx1);




%%%%%% Calculate tensor through Fourier
xiN = 1/2/dx1;
zetaN = 1/2/dx2;
[xi,zeta]=meshgrid(...
    linspace(-xiN,xiN,nx1),... Set grid in f-k domain (Nyquist = 1/2/dxi)
    linspace(-zetaN,zetaN,nx2));
CONSTANT = 2*pi;
tF = CONSTANT*1i*fftshift(fft2(ifftshift(f)));
tf1 = real(fftshift(ifft2(ifftshift(tF.*xi))));
tf2 = real(fftshift(ifft2(ifftshift(tF.*zeta))));

% tF = CONSTANT*1i*fft2(f);
% tf1 = (ifft2(tF.*fftshift(xi)));
% tf2 = (ifft2(tF.*fftshift(zeta)));

T2(:,:,1,1)=tf1.*conj(tf1);
T2(:,:,2,2)=tf2.*conj(tf2);
T2(:,:,2,1)=tf2.*conj(tf1);
T2(:,:,1,2)=tf1.*conj(tf2);
T2 = real(T2);

%%% Re(f*conj(f))
mult_of_real = real(tf2(round(nx2/2),:)).*real(conj(tf2(round(nx2/2),:)));

%%% Re(f)*Re(conj(f))
real_of_mult = real(tf2(round(nx2/2),:).*conj(tf2(round(nx2/2),:)));


subplot(311)
plot(dfdx2(round(nx2/2),:),'b');hold on;
plot(real(tf2(round(nx2/2),:)),'r')
title('du / dx_2')
axis tight
legend('by Gradient','By Fourier')
subplot(312)
plot(dfdx2(round(nx2/2),:).*dfdx2(round(nx2/2),:),'b');hold on;
plot(mult_of_real,'r')
title('d^2u / dx^2_2')
legend('by Gradient','By Fourier: Re(f)*Re(conj(f))')
axis tight
subplot(313)
plot(dfdx2(round(nx2/2),:).*dfdx2(round(nx2/2),:),'b');hold on;
plot(real_of_mult,'r')
title('d^2u / dx^2_2')
legend('by Gradient','By Fourier: Re(f*conj(f)) ')
axis tight
