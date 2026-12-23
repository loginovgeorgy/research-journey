function temp=F_Derives(x0,ABCD,Sou,Rec,V)
XYZ=[Sou;x0 F_FlatS(x0,ABCD);Rec(1:2) Rec(3)];

dl1=XYZ(2:end-1,:)-XYZ(1:end-2,:);
dl2=XYZ(3:end,:)-XYZ(2:end-1,:);
VL1=sqrt(sum(dl1.^2,2)).*V(1:end-1);
VL2=sqrt(sum(dl2.^2,2)).*V(2:end);

qx=(ABCD(:,1)./ABCD(:,3));
qy=(ABCD(:,2)./ABCD(:,3));
temp=[((dl1(:,1)+qx.*dl1(:,3))./VL1)-((dl2(:,1)+qx.*dl2(:,3))./VL2),...
    ((dl1(:,2)+qy.*dl1(:,3))./VL1)-((dl2(:,2)+qy.*dl2(:,3))./VL2)];

% temp=(((X-Xs)+A*(Z-Zs))/(l1*V1))-(((Xr-X)+A*(Zr-Z))/(l2*V2));
end