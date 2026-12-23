function Z = F_FlatLine(XY,K)
if size(K,1) == 1
    Z = (K(1).*XY+K(3)).*(K(2).^(-1));
else
    Z = (K(:,1).*XY(:,1)+K(:,3)).*(K(:,2).^(-1));
end
end