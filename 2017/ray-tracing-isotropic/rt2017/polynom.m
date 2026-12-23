function xp = polynom(x,order)

nf = size(x,2);
ns = size(x,1);
xp = zeros(ns,nf*order);
for k = 1:order
    xp(:,((k-1)*nf + 1):k*nf) = x.^k;
end

xp = cat(2,ones(ns,1),xp);
% xp = cat(2, ones(ns,1), xp,  cos(xp(:,1:2:end).*xp(:,2:2:end)), sin(x));
% xp = cat(2, ones(ns,1), xp, sin(x));
end