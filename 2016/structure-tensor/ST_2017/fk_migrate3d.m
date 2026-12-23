% function [g,g1,g2,g3, g12, g13]=fk_migrate3d(f,v,t0);
function [A]=fk_migrate3d(f,v,g,t,ff);
[N1t,N2t,N3t]=size(f);
[xi1,xi2,xi3]=ndgrid((-N1t/2:N1t/2-1),(-N2t/2:N2t/2-1),(-N3t/2:N3t/2-1));
gauss=exp(-.1*(xi1.^2+xi2.^2+xi3.^2));gauss=gauss/sum(gauss(:));
omega=v.*sqrt(xi1.^2+xi2.^2+xi3.^2);
F=fftshift(fftn(fftshift(f)));

% sum(gauss(:))

% F(:,1)=0;F(1,:)=0;
h=zeros(N1t,N2t,N3t);
h1=zeros(N1t,N2t,N3t);
h2=zeros(N1t,N2t,N3t);
h3=zeros(N1t,N2t,N3t);
h4=zeros(N1t,N2t,N3t);
h5=zeros(N1t,N2t,N3t);
A=zeros(15,N1t,N2t,N3t);
B=zeros(15,N1t,N2t,N3t);
for j=1:length(g),
  Fs=exp(2*pi*1i*t(j)*omega).*F;
  h =fftshift(ifftn(fftshift(Fs)));
  h1=fftshift(ifftn(fftshift(Fs.*xi1)));
  h2=fftshift(ifftn(fftshift(Fs.*xi2)));
  h3=fftshift(ifftn(fftshift(Fs.*xi3)));
  h4=fftshift(ifftn(fftshift(-Fs.*sqrt(xi1.^2+xi2.^2))));
  h5=fftshift(ifftn(fftshift(-Fs.*sqrt(xi1.^2+xi3.^2))));
  
%   A(1 ,:,:,:)=A(1 ,:,:,:)+g(j)*reshape(conj(h1).*h1,1,N1t,N2t,N3t);
%   A(2 ,:,:,:)=A(2 ,:,:,:)+g(j)*reshape(conj(h2).*h1,1,N1t,N2t,N3t);
%   A(3 ,:,:,:)=A(3 ,:,:,:)+g(j)*reshape(conj(h3).*h1,1,N1t,N2t,N3t);
%   A(4 ,:,:,:)=A(4 ,:,:,:)+g(j)*reshape(conj(h4).*h1,1,N1t,N2t,N3t);
%   A(5 ,:,:,:)=A(5 ,:,:,:)+g(j)*reshape(conj(h5).*h1,1,N1t,N2t,N3t);
%   A(6 ,:,:,:)=A(6 ,:,:,:)+g(j)*reshape(conj(h2).*h2,1,N1t,N2t,N3t);
%   A(7 ,:,:,:)=A(7 ,:,:,:)+g(j)*reshape(conj(h3).*h2,1,N1t,N2t,N3t);
%   A(8 ,:,:,:)=A(8 ,:,:,:)+g(j)*reshape(conj(h4).*h2,1,N1t,N2t,N3t);
%   A(9 ,:,:,:)=A(9 ,:,:,:)+g(j)*reshape(conj(h5).*h2,1,N1t,N2t,N3t);
%   A(10,:,:,:)=A(10,:,:,:)+g(j)*reshape(conj(h3).*h3,1,N1t,N2t,N3t);
%   A(11,:,:,:)=A(11,:,:,:)+g(j)*reshape(conj(h4).*h3,1,N1t,N2t,N3t);
%   A(12,:,:,:)=A(12,:,:,:)+g(j)*reshape(conj(h5).*h3,1,N1t,N2t,N3t);
%   A(13,:,:,:)=A(13,:,:,:)+g(j)*reshape(conj(h4).*h4,1,N1t,N2t,N3t);
%   A(14,:,:,:)=A(14,:,:,:)+g(j)*reshape(conj(h5).*h4,1,N1t,N2t,N3t);
%   A(15,:,:,:)=A(15,:,:,:)+g(j)*reshape(conj(h5).*h5,1,N1t,N2t,N3t);  
  
  
  B(1 ,:,:,:)=reshape(conj(h1).*h1,1,N1t,N2t,N3t);
  B(2 ,:,:,:)=reshape(conj(h2).*h1,1,N1t,N2t,N3t);
  B(3 ,:,:,:)=reshape(conj(h3).*h1,1,N1t,N2t,N3t);
  B(4 ,:,:,:)=reshape(conj(h4).*h1,1,N1t,N2t,N3t);
  B(5 ,:,:,:)=reshape(conj(h5).*h1,1,N1t,N2t,N3t);
  B(6 ,:,:,:)=reshape(conj(h2).*h2,1,N1t,N2t,N3t);
  B(7 ,:,:,:)=reshape(conj(h3).*h2,1,N1t,N2t,N3t);
  B(8 ,:,:,:)=reshape(conj(h4).*h2,1,N1t,N2t,N3t);
  B(9 ,:,:,:)=reshape(conj(h5).*h2,1,N1t,N2t,N3t);
  B(10,:,:,:)=reshape(conj(h3).*h3,1,N1t,N2t,N3t);
  B(11,:,:,:)=reshape(conj(h4).*h3,1,N1t,N2t,N3t);
  B(12,:,:,:)=reshape(conj(h5).*h3,1,N1t,N2t,N3t);
  B(13,:,:,:)=reshape(conj(h4).*h4,1,N1t,N2t,N3t);
  B(14,:,:,:)=reshape(conj(h5).*h4,1,N1t,N2t,N3t);
  B(15,:,:,:)=reshape(conj(h5).*h5,1,N1t,N2t,N3t);  


%   B(1 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h1).*h1)))))),1,N1t,N2t,N3t);
%   B(2 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h2).*h1)))))),1,N1t,N2t,N3t);
%   B(3 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h3).*h1)))))),1,N1t,N2t,N3t);
%   B(4 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h1)))))),1,N1t,N2t,N3t);
%   B(5 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h1)))))),1,N1t,N2t,N3t);
%   B(6 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h2).*h2)))))),1,N1t,N2t,N3t);
%   B(7 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h3).*h2)))))),1,N1t,N2t,N3t);
%   B(8 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h2)))))),1,N1t,N2t,N3t);
%   B(9 ,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h2)))))),1,N1t,N2t,N3t);
%   B(10,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h3).*h3)))))),1,N1t,N2t,N3t);
%   B(11,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h3)))))),1,N1t,N2t,N3t);
%   B(12,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h3)))))),1,N1t,N2t,N3t);
%   B(13,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h4)))))),1,N1t,N2t,N3t);
%   B(14,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h4)))))),1,N1t,N2t,N3t);
%   B(15,:,:,:)=reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h5)))))),1,N1t,N2t,N3t);  

  
  A(1 ,:,:,:)=A(1 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h1).*h1)))))),1,N1t,N2t,N3t);
  A(2 ,:,:,:)=A(2 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h2).*h1)))))),1,N1t,N2t,N3t);
  A(3 ,:,:,:)=A(3 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h3).*h1)))))),1,N1t,N2t,N3t);
  A(4 ,:,:,:)=A(4 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h1)))))),1,N1t,N2t,N3t);
  A(5 ,:,:,:)=A(5 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h1)))))),1,N1t,N2t,N3t);
  A(6 ,:,:,:)=A(6 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h2).*h2)))))),1,N1t,N2t,N3t);
  A(7 ,:,:,:)=A(7 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h3).*h2)))))),1,N1t,N2t,N3t);
  A(8 ,:,:,:)=A(8 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h2)))))),1,N1t,N2t,N3t);
  A(9 ,:,:,:)=A(9 ,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h2)))))),1,N1t,N2t,N3t);
  A(10,:,:,:)=A(10,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h3).*h3)))))),1,N1t,N2t,N3t);
  A(11,:,:,:)=A(11,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h3)))))),1,N1t,N2t,N3t);
  A(12,:,:,:)=A(12,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h3)))))),1,N1t,N2t,N3t);
  A(13,:,:,:)=A(13,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h4).*h4)))))),1,N1t,N2t,N3t);
  A(14,:,:,:)=A(14,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h4)))))),1,N1t,N2t,N3t);
  A(15,:,:,:)=A(15,:,:,:)+g(j)*reshape(ifftshift(ifftn(ifftshift(fftshift(fftn(fftshift(gauss))).*fftshift(fftn(fftshift(conj(h5).*h5)))))),1,N1t,N2t,N3t);
  
%   slice(real(h),N1t/2,N2t/2,N3t/2);colormap(gray);view(30,45);
%   slice(real(gauss),N1t/2,N2t/2,N3t/2);colormap(gray);view(30,45);
%   aa=zeros(N1t,N2t);aa(:,:)=h(:,:,33);imagesc(real(aa));
% imagesc(real([gauss(:,:,33)]))
  
% tmp=B(:,N1t/2+1,N2t/2+1,N3t/2+1);AA=zeros(5);AA([1:5, 7:10, 13:15, 19:20, 25])=real(tmp);AA([6 11:12 16:18 21:24])=real(tmp([2 3 7 4 8 11 5 9 12 14]));
% tmp=A(:,N1t/2+1,N2t/2+1,N3t/2+1);BB=zeros(5);BB([1:5, 7:10, 13:15, 19:20, 25])=real(tmp);BB([6 11:12 16:18 21:24])=real(tmp([2 3 7 4 8 11 5 9 12 14]));
% subplot(1,2,1);imagesc([AA BB ff*ff']);
% subplot(1,2,2);imagesc(real([h1(:,:,N3t/2+1)]));
imagesc(real([h(:,:,N3t/2+1)]));

% keyboard;
  drawnow;
end;





