function [Time,G] = f_traveltime_2D(xy,sou,rec,V,Approx,horizon,interface)

nh = length(horizon);

xyz = zeros(nh,2);
qx = zeros(nh,1);
for h = 1:nh
    [xyz(h,:),qx(h,:)] = point_approximation_2D(Approx,xy(h,:),horizon(h));
end
XYZ = [sou;xyz;rec];

l = circshift(XYZ,-1)-XYZ;
l = sqrt(sum(l.^2,2));
Time = 10*sum(l(1:(end-1))./V(:));

% if abs(interface - xy) <=qx
%     Time = Time+1;
% end
if nargout > 1
    dl1 = XYZ(2:end-1,:)-XYZ(1:end-2,:);
    dl2 = XYZ(3:end,:)-XYZ(2:end-1,:);
    VL1 = sqrt(sum(dl1.^2,2)).*V(1:end-1);
    VL2 = sqrt(sum(dl2.^2,2)).*V(2:end);
    
    G = ((dl1(:,1)+qx.*dl1(:,2))./(VL1+0))-((dl2(:,1)+qx.*dl2(:,2))./(VL2+0));
end

end


% ((x1-x0) + qx*(z(x1)-z(x0)))/v1 -((xn-x1) + qx*(z(xn)-z(x1)))/v2