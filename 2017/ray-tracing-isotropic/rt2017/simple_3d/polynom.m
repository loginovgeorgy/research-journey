function xp = polynom(x,order)

nf = size(x,2);
ns = size(x,1);
xp = zeros(ns,nf*order);
for k = 1:order
    xp(:,((k-1)*nf + 1):k*nf) = x.^k;
end

xp = cat(2,ones(ns,1),xp);

end