function Z=F_FlatS2(X,Y,K)
Z=(K(1).*X+K(2).*Y+K(4)).*(K(3).^(-1));
end