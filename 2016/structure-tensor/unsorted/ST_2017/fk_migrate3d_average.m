% function [g,g1,g2,g3, g12, g13]=fk_migrate3d(f,v,t0);
function [h]=fk_migrate3d_average(f,g,t,d);
[N1,N2,N3]=size(f);
[xi1,xi2,xi3]=ndgrid((-N1/2:N1/2-1),(-N2/2:N2/2-1),(-N3/2:N3/2-1));
[x1,x2,x3]=ndgrid(linspace(-1/2,1/2-1/N1,N1),linspace(-1/2,1/2-1/N2,N2),linspace(-1/2,1/2-1/N3,N3));
% gauss=exp(-.1*(xi1.^2+xi2.^2+xi3.^2));gauss=gauss/sum(gauss(:));
% omega=1.*sqrt(xi1.^2+xi2.^2+xi3.^2);
omega = sign(xi3).*sqrt(xi1.^2+xi2.^2+xi3.^2);
F=fftshift(fftn(fftshift(f)));

for j=1:ceil(size(F,1)/2-1), F(j,:,:)=0*F(j,:,:);end;

% d=d./sqrt(sum(d.^2));

h=zeros(N1,N2,N3);
for j=1:length(t);
    t(j),
  Fs=exp(2*pi*1i*t(j)*omega).*F;
  x1n=-N1*(x1(:)-t(j)*reshape(d(:,:,:,1),N1*N2*N3,1));
  x2n=-N2*(x2(:)-t(j)*reshape(d(:,:,:,2),N1*N2*N3,1));
  x3n=-N3*(x3(:)-t(j)*reshape(d(:,:,:,3),N1*N2*N3,1));
% hh=fftshift(ifftn(fftshift(Fs)));
  hpart=reshape(usfft3d([N1 N2 N3],x1n,x2n,x3n,Fs,0,1e-6),N1,N2,N3)/(N1*N2*N3);
  h=h+g(j)*hpart;
end;