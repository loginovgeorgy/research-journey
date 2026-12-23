function Z = F_FlatSurf(XY,K)

Z=((K(:,1).*XY(:,1)+K(:,2).*XY(:,2)+K(:,4)).*(K(:,3).^(-1)));
end