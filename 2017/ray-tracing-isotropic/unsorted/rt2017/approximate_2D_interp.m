clear variables;close all;

dx = 1;
x0 = -1000;
x = x0:dx:-x0;
fz = @(x) sin(.05*x);
Z = fz(x) + 20 + .5*randn(size(x));
nn = length(x);
za = nan(nn,1);
n_points = 4;
order = 4;
lambda = 2;
tic
for k = 1:nn-1
    
    xc = x(k) + dx/2;
    
    ind = (-n_points:n_points) + round((xc-x0)/dx);
    ind = ind(ind>0 & ind<nn);
    
    px = reshape(x(ind),[],1);
    pz = reshape(Z(ind),[],1);
    
    xq = ind*dx - (dx*round((xc-x0)/dx) - xc);
    vq = interp1(px,pz,xq);
    
    jxc = (xc - xq(1))/dx + 1;
    za(k) = vq(jxc);
end
toc
plot(Z);hold on;
plot(za)

