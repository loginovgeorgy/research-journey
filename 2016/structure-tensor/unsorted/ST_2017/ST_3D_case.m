% 08.05.2017
close all; clear variables;


Gauss2D = @(K,x1,x2,a1,a2) (1/(K*a1*a2))*exp(-(x1.^2/a1)-(x2.^2/a1));
signal2 = @(alpha,beta,freq,gamma,t) (exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(freq*t+gamma*t.^2));
signal = @(x,t,f) (1-2*pi*pi*f*f*(x-t).^2).*exp(-pi*pi*f*f*(x-t).^2);

f0 = 20;
fs = 100;
dx1 = 1/2/fs;
nx1 = 64;
x1 = 0:dx1:(nx1-1)*dx1;

nx2 = 12;
dx2 = 1/2/fs;%10;
x2 = 0:dx2:(nx2-1)*dx2;

nx3 = 4;
dx3 = 1/2/fs;%10;
x3 = 0:dx3:(nx3-1)*dx3;


vel = 1;

alpha = 1000;beta = .5;freq = 40;gamma = 40;

[X2,X3] = ndgrid(x2,x3);
t0 = 0*sqrt(X2.^2 + X3.^2)/vel;

% t0 = -(x2)./vel;
t0 = t0 - min(t0(:)) + .5*mean(x1(:));
t =  repmat(x1',1,nx2,nx3) - permute(repmat(t0,1,1,nx1),[3 1 2]);
f = signal2(alpha,beta,freq,gamma,t);

t0 = -sqrt(X2.^2 + X3.^2)/vel;
t0 = t0 - min(t0(:)) + .6*mean(x1(:));
t =  repmat(x1',1,nx2,nx3) - permute(repmat(t0,1,1,nx1),[3 1 2]);
alpha = 100;beta = .5;freq = 20;gamma = 40;

f = f + signal2(alpha,beta,freq,gamma,t);

% f = [zeros(nx1,10) f zeros(nx1,10)];

% al1 = 1;al2 = 1;
% [X1,X2] = ndgrid(x1, x2);
% f = f.*Gauss2D(pi^(2/3),X1-mean(X1(:)),X2-mean(X2(:)),al1,al2);

% eigAng = s_tensor(f,dx1,dx2);
% T0 = .1;

% g1 = fk_migrate(f,T0);
% g1 = real(g1);

g = ones(length(x1),1);
% g=exp(log(1e-2)*(linspace(-1,1,length(x1)).^2));g=g/sum(g);

% d = zeros(size(f,1),size(f,2),size(f,3),3);
% d(:,:,:,2) = -1;
% d(:,:,:,3) = -1;
d = zeros(size(f,1),size(f,2),size(f,3),3);
d(:,:,:,2) = -1;
d(:,:,:,3) = 1;
% vec = 

g2 = fk_migrate3d_average(f,g,x1,d);
g2 = real(g2);

% G = Gauss2D(pi^(2/3),jX1,jX2,al1,al2);
% G = G / max(abs(G(:)));
% c = real(fftshift(ifft2(fftshift(b.*G))));

subplot(121)
imagesc(reshape(f,nx1,[]))
title('f')
axis equal tight;
subplot(122)
imagesc(reshape(g2,nx1,[]))
title('fk_migrate')
axis equal tight;
% subplot(133)
% imagesc(g2)
% title('fk_migrate_average')
% axis equal tight;
%%
% % [X1,X2]=meshgrid(x1, x2);
% % 
% % angles=30;am=1;f=0*X1;
% % omega=12;decay=100;
% % 
% % xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
% % xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
% % f=f+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
% % f=f/abs(max(f(:))); f=f+0.0*randn(size(f));
% % NZ = randn(size(f));
% % NZ = NZ/max(abs(NZ(:)));
% % f = f + NZ*.1;
%  
% [dfdx1,dfdx2] = gradient(f,dx1,dx2);
% 
% dfdx1 = sum(dfdx1,2);
% dfdx2 = sum(dfdx2,2);
% 
% windowSize = 50;
% b = (1/windowSize)*ones(1,windowSize);
% 
% T1(:,1) = (dfdx1(:).*dfdx1(:));
% T1(:,2) = (dfdx2(:).*dfdx2(:));
% T1(:,3) = (dfdx1(:).*dfdx2(:));
% T1(:,4) = (dfdx2(:).*dfdx1(:));
% T1 = filter(b,1,T1);
% eigVal = zeros(nx1,1);
% eigVec = zeros(nx1,2);
% eigAng = zeros(nx1,1);
% for k = 1:length(T1)
%     [U,S,V] = svd([T1(k,1) T1(k,3);T1(k,4) T1(k,2)]);
%     [tmpS,index] = sort(diag(S),'descend');
%     V = V(:,index);
%     eigVal(k) = max(abs(S(:)));
%     
%     eigVec(k,:) = V(:,index(1))';
%     if eigVec(k,2)<0
%             eigVec(k,:) = -eigVec(k,:);
%     end
%         
%     eigAng(k) = acos(dot([eigVec(k,:)],[0 1]))*180/pi;
% % eigAng(k) = atan2(eigVec(k,2),eigVec(k,1))*180/pi;
% end
% 
% subplot(2,2,[1, 3])
% imagesc(f)
% colormap(gray)
% axis equal tight;
% 
% subplot(222)
% plot(eigVal)
% subplot(224)
% plot(eigAng)
% % % angles=-30;am=1;f1=0*X1;
% % % omega=12;decay=0;
% % % 
% % % xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
% % % xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
% % % f1=f1+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
% % % f1=f1/abs(max(f1(:))); f1=f1+0.0*randn(size(f1));
% % % f = f + f1;
% 
% % S = fftshift(fft2(f));
% % subplot(121)
% % imagesc(f);
% % colormap(gray)
% % axis equal tight;
% % 
% % subplot(122)
% % imagesc(abs(S));
% % colormap(gray)
% % axis equal tight;

