clear variables;close all;



x0 = 10;
xn = 20;
nx = 10;
x = linspace(x0,xn,nx);
dx = x(2)-x(1);

f = .5;
% Z = 2*x;
% Z2 = 2*ones(size(x));

% Z = x.^2;
Z = x*sin(10*pi/180);
Z2 = 2*x;
xp = x;
[~, mux, sigmax] = featureNormalize(x);  % Normalize
% dx = xp(2)-xp(1);
% x0 = xp(1);
horizon = struct('dx',dx,'nx',nx,'x0',x0,'Z',Z(:),'mux',mux,'sigmax',sigmax);

% x2 = x(55:60);
% z2 = Z(55:60);
% px = polynom(x2(:),2);
% thetta = pinv(px'*px)*px'*z2(:);
% plot(x,Z,'r');hold on;
% plot(x2,px*thetta,'k');hold on;
%%



%%
Approx.type = 'normalEq';
Approx.n_points = 1;
Approx.order = 2;
Approx.lambda = 0;
Approx.deps_x = 0.01;
Approx.deps_y = .5;
nn = 2;
xc = linspace(xp(1),xp(end),40);

for k = 1:length(xc)
    [xyz(k,:), dzdx(k)] = point_approximation_2D(Approx,xc(k),horizon);
end
% xyz(:,1) = xyz(:,1)*sigmax + mux;
% xyz(:,2) = xyz(:,2)*sigmaz + muz;
plot(x,Z,'k');hold on;
plot(xyz(:,1),xyz(:,2),'.r');hold on

% quiver(x,Z,nn*gradient(x),nn*gradient(Z),'k','AutoScale','off')
quiver(x,Z,nn*gradient(Z),-nn*gradient(x),'k','AutoScale','off')
% quiver(xyz(:,1),xyz(:,2),gradient(xyz(:,1)),gradient(xyz(:,2)),'r','AutoScale','off')
% quiver(xyz(:,1),xyz(:,2),Approx.deps_x*ones(size(dzdx')),Approx.deps_x*dzdx','r','AutoScale','off')
quiver(xyz(:,1),xyz(:,2),Approx.deps_x*ones(size(dzdx')),dzdx','r','AutoScale','off')

% plot(x,Z2,'g');hold on;
% plot(xyz(:,1),dzdx,'b');hold on
axis equal tight