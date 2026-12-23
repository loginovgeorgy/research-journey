function [g,gx,gy,gt]=fk_migrate(f,t0)
[N1,N2]=size(f);
[zeta,xi]=ndgrid((-N1/2:N1/2-1)*N1/N1,(-N2/2:N2/2-1)*N2/N2);
omega=1*sign(zeta).*sqrt(xi.^2+zeta.^2);
% omega=1.*sqrt(xi.^2+zeta.^2);
F=fftshift(fft2(fftshift(f)));
% omega=sin(pi*omega/N1)*N1/pi;

% keyboard;

F(:,1)=0;F(1,:)=0;
g=zeros(N1,N2,numel(t0));gx=zeros(N1,N2,numel(t0));gy=zeros(N1,N2,numel(t0));gt=zeros(N1,N2,numel(t0));
for j=1:length(t0),
  Fs=exp(2*pi*1i*t0(j)*omega).*F;
  g(:,:,j)=fftshift(ifft2(fftshift(Fs)));
  gx(:,:,j)=1i*fftshift(ifft2(fftshift(Fs.*xi)));
  gy(:,:,j)=1i*fftshift(ifft2(fftshift(Fs.*zeta)));
  gt(:,:,j)=1i*fftshift(ifft2(fftshift(Fs.*omega)));
end;




