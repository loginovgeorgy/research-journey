function T=structure_tensor_2d(f,nx)
[N1,N2]=size(f);


f=make_analytic(f);
[xi,zeta]=ndgrid((-N1/2:N1/2-1),(-N2/2:N2/2-1));
% omega=sqrt(xi.^2+zeta.^2);

r=sqrt((zeta/N1).^2+(xi/N2).^2);
bandlimit=(r<=0.25)+(r>0.25).*(r<0.5).*(0.5-0.5*sin( pi*4*(r-0.375))).^2;
% % xif=sin(pi*xi/N1)./(pi*xi/N1^2+1e-12);xif(:,N1/2+1)=N1;
% % zetaf=sin(pi*zeta/N1)./(pi*zeta/N1^2+1e-12);zetaf(N2/2+1,:)=N1;
% % omegaf=sin(pi*omega/N1)./(pi*omega/N1^2+1e-12);omegaf(N1/2+1,N2/2+1)=N1;
% % omegaf=sqrt(xif.^2+zetaf.^2);
% 
% % F=fftshift(fft2(fftshift(f)));F(:,1)=0;F(1,:)=0;
F=fftshift(fft2(fftshift(f))).*bandlimit;F(:,1)=0;F(1,:)=0;
% t0=1/min(N1,N2);
% Fs=exp(2*pi*1i*t0*omega).*F;
f1=1i*fftshift(ifft2(fftshift(F.*xi)));
f2=1i*fftshift(ifft2(fftshift(F.*zeta)));
% ft=1i*fftshift(ifft2(fftshift(Fs.*omega)));


[x1,x2]=meshgrid(-N2/2:N2/2-1,-N1/2:N1/2-1);
if (nx==0), gaussfilter=zeros(N1,N2);gaussfilter(N1/2+1,N2/2+1)=1;Fgauss=fft2(gaussfilter);else
gaussfilter=exp(log(0.5)*((x1/nx).^2+(x2/nx).^2));gaussfilter=gaussfilter/sum(gaussfilter(:));
Fgauss=fft2(gaussfilter);
end;
FFgauss=fft2(gaussfilter,2*N1,2*N2);
% keyboard;
%T=zeros(N1,N2,3,3);
T=zeros(N1,N2,2,2);
    tmp=fft2(f1.*conj(f1),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,1,1)=tm;
    tmp=fft2(f1.*conj(f2),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,1,2)=tm;
%     tmp=fft2(f1.*conj(ft),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
%   T(:,:,1,3)=tm;
    tmp=fft2(f2.*conj(f1),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,2,1)=tm;
    tmp=fft2(f2.*conj(f2),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,2,2)=tm;
%     tmp=fft2(f2.*conj(ft),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
%   T(:,:,2,3)=tm;
%     tmp=fft2(ft.*conj(f1),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
%   T(:,:,3,1)=tm;
%     tmp=fft2(ft.*conj(f2),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
%   T(:,:,3,2)=tm;
%     tmp=fft2(ft.*conj(ft),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
%   T(:,:,3,3)=tm;
