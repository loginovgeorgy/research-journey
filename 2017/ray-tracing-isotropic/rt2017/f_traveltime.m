function [Time,G] = f_traveltime(xy,sou,rec,V,Approx,horizon)

nh = length(horizon);

xyz = zeros(nh,3);
qx = zeros(nh,1);
qy = zeros(nh,1);
for h = 1:nh
    [xyz(h,:),qx(h,:),qy(h,:),~,~,~,~,add] = point_approximation(Approx,xy(h,:),horizon(h));
end
XYZ = [sou;xyz;rec];

l = circshift(XYZ,-1)-XYZ;
l = sqrt(sum(l.^2,2));
Time = (sum(l(1:(end-1))./V(:)));

if nargout > 1
    dl1 = XYZ(2:end-1,:)-XYZ(1:end-2,:);
    dl2 = XYZ(3:end,:)-XYZ(2:end-1,:);
    VL1 = sqrt(sum(dl1.^2,2)).*V(1:end-1);
    VL2 = sqrt(sum(dl2.^2,2)).*V(2:end);
    
    G = [((dl1(:,1)+qx.*dl1(:,3))./VL1)-((dl2(:,1)+qx.*dl2(:,3))./VL2),...
        ((dl1(:,2)+qy.*dl1(:,3))./VL1)-((dl2(:,2)+qy.*dl2(:,3))./VL2)];
end

end


% ((x1-x0) + qx*(z(x1)-z(x0)))/v1 -((xn-x1) + qx*(z(xn)-z(x1)))/v2