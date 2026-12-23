clear variables;
close all;

n=64;
line = (-n/2:n/2-1)/n;
% line = (0:n-1)/n;
[X,Y]=ndgrid(line);
angles=60;

U=X*cos(angles*pi/180)-Y*sin(angles*pi/180);
W=X*sin(angles*pi/180)+Y*cos(angles*pi/180);

% fUW = real(exp(U.^2-W.^2 + 4*2*pi*1i*W));
% fXY = real(exp(X.^2-Y.^2 + 4*2*pi*1i*Y));
fUW = sin(20*W);
fXY = sin(20*Y); 

%%
xRecIn = [U(:) W(:)];
[xRecOut,dx,dy,du,dw,dudx,dudy,dwdx,dwdy,u,w,x,y] = F_RotateSurvay(xRecIn,n,n);

% u = xRecIn(n,:) - xRecIn(1,:);
% w = xRecIn((n-1)*n+1,:) - xRecIn(1,:);
% 
% dudx = u(1)/norm(u);dudy = u(2)/norm(u);
% dwdx = w(1)/norm(w);dwdy = w(2)/norm(w);
% 
% % u = reshape(u,[],1);w = reshape(w,[],1);
% % AV = [u/norm(u) w/norm(w)];
% u = reshape(u,1,[]);w = reshape(w,1,[]);
% AV = [u/norm(u); w/norm(w)];
% 
% AX = (AV^(-1));
% 
% xRecOut = xRecIn*AX;
% 
% du = sqrt(sum((xRecIn(2,:) - xRecIn(1,:)).^2));
% dw = sqrt(sum((xRecIn(n+1,:) - xRecIn(1,:)).^2));
% 
% dx = sqrt(sum((xRecOut(2,:) - xRecOut(1,:)).^2));
% dy = sqrt(sum((xRecOut(n+1,:) - xRecOut(1,:)).^2));
% 
% x = xRecOut(n,:) - xRecOut(1,:);
% y = xRecOut((n-1)*n+1,:) - xRecOut(1,:);


%%%%%% Calculate tensor through Gradient
[dfdu,dfdw] = gradient(fUW,du,dw);
dfdx1 = dfdu*dudx + dfdw*dwdx;
dfdy1 = dfdu*dwdx + dfdw*dwdy;

[dfdx0,dfdy0] = gradient(fXY,dx,dx);


figure('color',[1 1 1]);
plot(xRecOut(:,1),xRecOut(:,2),'color',[1 0 0],'linestyle','none','marker','^');hold on;axis tight equal;
quiver(xRecOut(1,1),xRecOut(1,2),x(1),x(2),'color',[.8 0 0]);hold on;
% quiver(xRecOut(1,1),xRecOut(1,2),y(1),y(2),'color',[.5 0 0]);hold on;

plot(xRecIn(:,1),xRecIn(:,2),'color',[0 0 1],'linestyle','none','marker','^');hold on;
quiver(xRecIn(1,1),xRecIn(1,2),u(1),u(2),'color',[0 0 .8]);hold on;
% quiver(xRecIn(1,1),xRecIn(1,2),w(1),w(2),'color',[0 0 .5]);hold on;

figure('color',[1 1 1]);
subplot(121)
imagesc(fXY);axis tight equal;colormap(gray);
subplot(122)
imagesc(fUW);axis tight equal;colormap(gray);

figure('color',[1 1 1]);
subplot(231)
imagesc(dfdx0);axis tight equal;colormap(gray);
subplot(234)
imagesc(dfdy0);axis tight equal;colormap(gray);

subplot(232)
imagesc(dfdx1);axis tight equal;colormap(gray);
subplot(235)
imagesc(dfdy1);axis tight equal;colormap(gray);

subplot(233)
imagesc(dfdu);axis tight equal;colormap(gray);
subplot(236)
imagesc(dfdw);axis tight equal;colormap(gray);