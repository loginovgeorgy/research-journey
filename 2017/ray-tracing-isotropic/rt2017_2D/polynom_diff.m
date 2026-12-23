function dz = polynom_diff(x,order,thetta,dn)
if nargin<4 || isempty(dn)
    dn = 1;
end
nf = size(x,2);
ns = size(x,1);
xp = zeros(ns,nf*order);
for k = 1:order
    xp(:,((k-1)*nf + 1):k*nf) = k*x.^(k-1);
end

xp = cat(2,zeros(ns,dn),xp);
dz = xp*thetta;
end