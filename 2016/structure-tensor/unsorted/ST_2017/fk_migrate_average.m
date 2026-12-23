function  g1 = fk_migrate_average(f,th1,t0)
f=f+1e-8*1i*rand(size(f));f=double(f);
[N1,N2]=size(f);
[zeta,xi]=ndgrid((-N1/2:N1/2-1),(-N2/2:N2/2-1));
[x,y]=ndgrid((-N1/2:N1/2-1)/N1,(-N2/2:N2/2-1)/N2);
omega= sign(zeta).*sqrt(xi.^2+zeta.^2);
% omega=sqrt(xi.^2+zeta.^2);
F=fftshift(fft2(fftshift(f)));

F(:,1)=0;F(1,:)=0;
g1=zeros(N1,N2);

vikt=cos(linspace(-pi/2,pi/2,length(t0)+2)).^1;
vikt=vikt(2:end-1);
vikt=vikt/sum(vikt);

for j=1:length(t0),
  Fs=exp(2*pi*1i*t0(j)*omega).*F;
  xx=x-t0(j)*sin(th1);
  yy=y-t0(j)*cos(th1);
  xx=mod(xx+0.5,1)-0.5;
  yy=mod(yy+0.5,1)-0.5;
  
  g1t=reshape(Vop(-yy(:)*N2,-xx(:)*N1,Fs),N1,N2)/(N1*N2);
%   g1t=reshape(Vop(-yy(:)*N2,-xx(:)*N1,Fs),N1,N2)/(N1*N2);
%   g1t=usfft2d_u2e(-yy*N2,-xx*N1, Fs, N1,N2, 0, 1e-5);
  
  g1=g1+vikt(j)*g1t;

end;
% g1=g1/length(t0);g2=g2/length(t0);
% g1=median(G1,3);g2=median(G2,3);

% gauss=exp(-1000*(x.^2+y.^2));imagesc(gauss);Fgauss=fft2(gauss);
% A11=fftshift(ifft2(fft2(abs(g1).^2 ).*Fgauss));
% A12=fftshift(ifft2(fft2(conj(g1).*g2).*Fgauss));
% A21=fftshift(ifft2(fft2(conj(g2).*g1).*Fgauss));
% A22=fftshift(ifft2(fft2(abs(g2).^2 ).*Fgauss));
% B1=fftshift(ifft2(fft2(conj(g1).*f).*Fgauss));
% B2=fftshift(ifft2(fft2(conj(g2).*f).*Fgauss));
% amp1=1./(A11.*A22-A12.*A21).*( A22.*B1-A12.*B2);
% amp2=1./(A11.*A22-A12.*A21).*(-A21.*B1+A11.*B2);
% keyboard;
% movie2avi(film, 'vagtest.avi')
% keyboard;






