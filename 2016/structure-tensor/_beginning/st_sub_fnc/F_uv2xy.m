%% *F_uv2xy* 
% performs translation from native (u,w) survay coordinates to cartesian (x,y)
% for a single patch
% the permomance is built on the rotation matrix calculation;
%
% % % InPut:
% xRecIn - patch coordinates, R(u(x,y),w(x,y))
% nx - number receivers in line
% ny - number of lines
% 
% xRecIn array must be ordered like [nx*ny, 3];
% the first 'nx' samples must be the receiver coordinates of the first line
% 
% % % OutPut:
% xRecOut - receiver coordinates R(u(x,y),w(x,y)) translated to R'(x,y)
% dx - sample of reseivers position in line; R(x,y)
% dy - sample of reseivers position between lines; R(x,y)
% du - du(x,y)
% dv - 
% dudx, dudy, dvdx, dvdy
% u - first line vector 
% v - 
% x - 
% y -
% AV - rotation matrix from R(u(x,y),w(x,y)) to R'(x,y)
function [du,dv,dudx,dudy,dvdx,dvdy,xRecXY,AV,dx,dy,u,v,x,y] = F_uv2xy(xRecUV,nx,ny)

if size(xRecUV,1) ~= nx*ny
    if size(size(xRecUV,2)) == nx*ny && (size(xRecUV,1)==2 || size(xRecUV,1)==3)
        xRecUV = xRecUV';
    else
        error('Wrong Receivers array');
        return;
    end
end
xRecUV = xRecUV(:,1:2);
um = mean(xRecUV(:,1));
vm = mean(xRecUV(:,2)); 
xRecUV(:,1) = xRecUV(:,1) - um;
xRecUV(:,2) = xRecUV(:,2) - vm;


u = xRecUV(nx,:) - xRecUV(1,:);
v = xRecUV((ny-1)*nx+1,:) - xRecUV(1,:);

dudx = u(1)/norm(u);dudy = u(2)/norm(u);
dvdx = v(1)/norm(v);dvdy = v(2)/norm(v);

u = reshape(u,1,[]);v = reshape(v,1,[]);
AV = [u/norm(u); v/norm(v)];

AX = (AV^(-1));

xRecXY = xRecUV*AX;

du = sqrt(sum((xRecUV(2,:) - xRecUV(1,:)).^2));
dv = sqrt(sum((xRecUV(nx+1,:) - xRecUV(1,:)).^2));

dx = sqrt(sum((xRecXY(2,:) - xRecXY(1,:)).^2));
dy = sqrt(sum((xRecXY(nx+1,:) - xRecXY(1,:)).^2));

x = xRecXY(nx,:) - xRecXY(1,:);
y = xRecXY((ny-1)*nx+1,:) - xRecXY(1,:);

xRecXY(:,1) = xRecXY(:,1) + um;
xRecXY(:,2) = xRecXY(:,2) + vm;
end