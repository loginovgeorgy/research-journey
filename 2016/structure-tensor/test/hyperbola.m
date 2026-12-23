function t = hyperbola(xyz,vec)


x0 = vec(1);
y0 = vec(2);
% z0 = vec(3);
% vel = vec(4);
vel = 12500;
z0 = 10000;
t = sqrt((xyz(:,1)-x0).^2 + (xyz(:,2)-y0).^2 + (xyz(:,3)-z0).^2)./vel;

% t = t/.002;
