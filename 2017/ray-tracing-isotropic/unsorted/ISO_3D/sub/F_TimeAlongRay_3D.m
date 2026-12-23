function [Time,G] = F_TimeAlongRay_3D(x0,ABCD,Sou,Rec,V)
XYZ = [Sou;x0 F_FlatSurf(x0,ABCD);Rec];
l = circshift(XYZ,-1)-XYZ;
l = sqrt(sum(l.^2,2));
Time = sum(l(1:(end-1))./V);
if nargout > 1
    dl1 = XYZ(2:end-1,:)-XYZ(1:end-2,:);
    dl2 = XYZ(3:end,:)-XYZ(2:end-1,:);
    VL1 = sqrt(sum(dl1.^2,2)).*V(1:end-1);
    VL2 = sqrt(sum(dl2.^2,2)).*V(2:end);
    
    qx = (ABCD(:,1)./ABCD(:,3));
    qy = (ABCD(:,2)./ABCD(:,3));
    G = [((dl1(:,1)+qx.*dl1(:,3))./VL1)-((dl2(:,1)+qx.*dl2(:,3))./VL2),...
        ((dl1(:,2)+qy.*dl1(:,3))./VL1)-((dl2(:,2)+qy.*dl2(:,3))./VL2)];
end
end
% ((x1-x0) + qx*(z(x1)-z(x0)))/v1 -((xn-x1) + qx*(z(xn)-z(x1)))/v2
