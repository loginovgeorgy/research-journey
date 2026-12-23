function [iTau0,iZ0,XY0,XX,YY,Xq,Yq] = F_GetInterpTau0(XYZ,time,nx,ny)

XY = XYZ(:,1:2);
z = XYZ(:,3);
nxi = (nx)*1;
nyi = (ny)*2;
if mod(nxi,2)==0;nxi = (nxi+1);end
if mod(nyi,2)==0;nyi = (nyi+1);end

xx0 = XY(1:nx,1); 
xx1 = linspace(xx0(1),xx0(end),nxi);
xx0 = linspace(xx0(1),xx0(end),nx);

yy0 = XY(1:nx:end,2); 
yy1 = linspace(yy0(1),yy0(end),nyi);
yy0 = linspace(yy0(1),yy0(end),ny);

[XX,YY] = meshgrid(xx0,yy0);
[Xq,Yq] = meshgrid(xx1,yy1);
TT = permute(reshape(time,nx,ny),[2 1]);
ZZ = permute(reshape(z,nx,ny),[2 1]);
Tq = interp2(XX,YY,TT,Xq,Yq,'line');
Zq = interp2(XX,YY,ZZ,Xq,Yq,'line');

iTau0 = (Tq(ceil(nyi/2),ceil(nxi/2)));
iZ0 = (Zq(ceil(nyi/2),ceil(nxi/2)));
XY0 = [Xq(ceil(nyi/2),ceil(nxi/2))...
    Yq(ceil(nyi/2),ceil(nxi/2))];

% figure;
% dt = .002;
% dz = .002*12500;
% surf(XX-mean(XX(:)),YY-mean(YY(:)),(VV*dz),'facecolor','r','edgecolor','none');hold on;
% surf(Xq-mean(XX(:)),Yq-mean(YY(:)),(Vq*dz),'facecolor','k','edgecolor','none');
% axis tight;
end