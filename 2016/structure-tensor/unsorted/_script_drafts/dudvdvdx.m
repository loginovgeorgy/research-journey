clear variables;
close all;
nx = 12;
ny = 4;
rec1 = [(0+ linspace(0,100,nx))' (0+ .4*linspace(0,100,nx))'];
rec2 = [(10+linspace(0,100,nx))' (10+.4*linspace(0,100,nx))'];
rec3 = [(20+linspace(0,100,nx))' (20+.4*linspace(0,100,nx))'];
rec4 = [(30+linspace(0,100,nx))' (30+.4*linspace(0,100,nx))'];

xRecIn = [rec1;rec2;rec3;rec4];

u0 = xRecIn(1,1);
w0 = xRecIn(1,2);
xRecIn(:,1) = xRecIn(:,1) - u0;
xRecIn(:,2) = xRecIn(:,2) - w0;

u = xRecIn(nx,:) - xRecIn(1,:);
w = xRecIn((ny-1)*nx+1,:) - xRecIn(1,:);

dudx = u(1)/norm(u);
dudy = u(2)/norm(u);
dwdx = w(1)/norm(w);
dwdy = w(2)/norm(w);

du = sqrt(sum((xRecIn(2,:) - xRecIn(1,:)).^2));
dw = sqrt(sum((xRecIn(nx+1,:) - xRecIn(1,:)).^2));

u1 = u/norm(u);
w1 = w/norm(w);

AV = [u1;w1;];
AX = (AV^(-1));

xRecOut = xRecIn*AX;

x = xRecOut(nx,:) - xRecOut(1,:);
y = xRecOut((ny-1)*nx+1,:) - xRecOut(1,:);
dx = sqrt(sum((xRecOut(2,:) - xRecOut(1,:)).^2));
dy = sqrt(sum((xRecOut(nx+1,:) - xRecOut(1,:)).^2));

rx = 1;ry = 1;
quiver(xRecIn(1,1),xRecIn(1,2),rx*x(1),rx*x(2),'color','r');hold on;
quiver(xRecIn(1,1),xRecIn(1,2),ry*y(1),ry*y(2),'color','r');hold on;

quiver(xRecIn(1,1),xRecIn(1,2),rx*u(1),rx*u(2),'color','b');hold on;
quiver(xRecIn(1,1),xRecIn(1,2),ry*w(1),ry*w(2),'color','b');hold on;

plot(xRecOut(:,1),xRecOut(:,2),'^r');hold on;
plot(xRecIn(:,1),xRecIn(:,2),'^b');hold on;

xRecOut2 = xRecOut*(AV);
u2 = xRecOut2(nx,:) - xRecOut2(1,:);
w2 = xRecOut2((ny-1)*nx+1,:) - xRecOut2(1,:);

plot(xRecOut2(:,1),xRecOut2(:,2),'^g');hold on;
quiver(xRecIn(1,1),xRecIn(1,2),rx*u2(1),rx*u2(2),'color','g');hold on;
quiver(xRecIn(1,1),xRecIn(1,2),ry*w2(1),ry*w2(2),'color','g');hold on;
