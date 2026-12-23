function T=time_extended_structure_tensor_3d(f,nx, dx1, dx2, dt)
[N1,N2,N3]=size(f);
[x1,x2]=meshgrid(-N2/2:N2/2-1,-N1/2:N1/2-1);
if (nx==0), gaussfilter=zeros(N1,N2);gaussfilter(N1/2+1,N2/2+1)=1;Fgauss=fft2(gaussfilter);else
gaussfilter=exp(log(0.5)*((x1/nx).^2+(x2/nx).^2));gaussfilter=gaussfilter/sum(gaussfilter(:));Fgauss=fft2(gaussfilter);
end;
FFgauss=fft2(gaussfilter,2*N1,2*N2);

r=sqrt((x1/N1).^2+(x2/N2).^2);

bandlimit=(r<=0.25)+(r>0.25).*(r<0.5).*(0.5-0.5*sin( pi*4*(r-0.375))).^2;
% bandlimit=bandlimit.*exp(-10*((x1/N1).^2+(x2/N2).^2));
for j=1:N3,
  f(:,:,j)=fftshift(ifft2(fftshift( fftshift(fft2(fftshift(f(:,:,j)))).*bandlimit)));
end;


avg=[3 10 3]'/16;dif=[-1 0 1]'/2;avg3=[0 1 0]';
% avg=[0 1 0]';dif=[-1 0 1]/2';
filt1=zeros(3,3,3);filt2=zeros(3,3,3);filt3=zeros(3,3,3);
for j1=1:3, for j2=1:3, for j3=1:3,
filt1(j1,j2,j3)=-dif(j1)*avg(j2)*avg3(j3)/(dx1);
filt2(j1,j2,j3)=-avg(j1)*dif(j2)*avg3(j3)/(dx2);
filt3(j1,j2,j3)=-avg(j1)*avg(j2)*dif(j3)/(dt);
end;end;end;
% filt1=zeros(2,1,1);filt1(:,:,:)=-dif/dx1;
% filt2=zeros(1,2,1);filt2(:,:,:)=-dif/dx2;
% filt3=zeros(1,1,2);filt3(:,:,:)=-dif/dt;



f1=zeros(N1,N2,N3-2);f2=zeros(N1,N2,N3-2);ft=zeros(N1,N2,N3-2);
f1(2:end-1,2:end-1,:)=convn(f,filt1,'valid');f2(2:end-1,2:end-1,:)=convn(f,filt2,'valid');ft(2:end-1,2:end-1,:)=convn(f,filt3,'valid');

% f1=zeros(N1,N2,N3-1);f2=zeros(N1,N2,N3-1);ft=zeros(N1,N2,N3-1);
% f1(2:end,1:end,:)=convn(f(:,:,2:end),filt1,'valid');
% f2(1:end,2:end,:)=convn(f(:,:,2:end),filt2,'valid');
% ft(:,:,:)=convn(f,filt3,'valid');




% keyboard;
T=zeros(N1,N2,3,3);
for j=1:N3-2,
    tmp=fft2(f1(:,:,j).*conj(f1(:,:,j)),2*N1,2*N2);
    tm=ifft2(FFgauss.*tmp);
    tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,1,1)=T(:,:,1,1)+tm/(N3-2);
    tmp=fft2(f1(:,:,j).*conj(f2(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,1,2)=T(:,:,1,2)+tm/(N3-2);
    tmp=fft2(f1(:,:,j).*conj(ft(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,1,3)=T(:,:,1,3)+tm/(N3-2);
    tmp=fft2(f2(:,:,j).*conj(f1(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,2,1)=T(:,:,2,1)+tm/(N3-2);
    tmp=fft2(f2(:,:,j).*conj(f2(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,2,2)=T(:,:,2,2)+tm/(N3-2);
    tmp=fft2(f2(:,:,j).*conj(ft(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,2,3)=T(:,:,2,3)+tm/(N3-2);
    tmp=fft2(ft(:,:,j).*conj(f1(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,3,1)=T(:,:,3,1)+tm/(N3-2);
    tmp=fft2(ft(:,:,j).*conj(f2(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,3,2)=T(:,:,3,2)+tm/(N3-2);
    tmp=fft2(ft(:,:,j).*conj(ft(:,:,j)),2*N1,2*N2);tm=ifft2(FFgauss.*tmp);tm=tm(N1+1+(-N1/2:N1/2-1),N2+1+(-N2/2:N2/2-1));
  T(:,:,3,3)=T(:,:,3,3)+tm/(N3-2);
 
  
  
%   T(:,:,1,1)=T(:,:,1,1)+fftshift(ifft2(fft2(f1(:,:,j).*conj(f1(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,1,2)=T(:,:,1,2)+fftshift(ifft2(fft2(f1(:,:,j).*conj(f2(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,1,3)=T(:,:,1,3)+fftshift(ifft2(fft2(f1(:,:,j).*conj(ft(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,2,1)=T(:,:,2,1)+fftshift(ifft2(fft2(f2(:,:,j).*conj(f1(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,2,2)=T(:,:,2,2)+fftshift(ifft2(fft2(f2(:,:,j).*conj(f2(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,2,3)=T(:,:,2,3)+fftshift(ifft2(fft2(f2(:,:,j).*conj(ft(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,3,1)=T(:,:,3,1)+fftshift(ifft2(fft2(ft(:,:,j).*conj(f1(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,3,2)=T(:,:,3,2)+fftshift(ifft2(fft2(ft(:,:,j).*conj(f2(:,:,j))).*Fgauss))/(N3-2);
%   T(:,:,3,3)=T(:,:,3,3)+fftshift(ifft2(fft2(ft(:,:,j).*conj(ft(:,:,j))).*Fgauss))/(N3-2);
end;
