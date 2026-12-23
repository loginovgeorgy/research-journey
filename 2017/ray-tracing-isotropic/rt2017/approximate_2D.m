clear variables;close all;

dx = 20;
x0 = 1;
xn = 2000;
x = x0:dx:xn;
n = length(x);

f = 0.003;
Z = -1000+150*sin(pi/2+f*x);

n_points = 2;
order = 1;
lambda = 0;

X = x0:20:xn;
nn = length(X);
za = nan(nn,1);
xa = nan(nn,1);
tic
for k = 1:nn-1
    xc = X(k)+rand-.5;
    ind = (-n_points:n_points) + round((xc-x0)/dx);
    ind = ind(ind>0 & ind<n);
    
    px = reshape(x(ind),[],1);
    pz = reshape(Z(ind),[],1);
    
    px = polynom(px,order);
    
    reg = lambda*eye(size(px,2),size(px,2));
    reg(1,1) = 0;
    thetta = pinv(px'*px + reg)*px'*pz;
    za(k) = polynom(xc,order)*thetta;
    xa(k) = xc;
end
toc
plot(x,Z);hold on;
plot(xa,za,'.')

