function [D] = F_dec2sph(XYZ)

XYZ = reshape(XYZ,[],3);
tmp = sqrt(sum(XYZ.^2,2));
XYZ = XYZ./repmat(tmp,1,3);

D(:,1) = (atan2(XYZ(:,2), XYZ(:,1)));
% D(:,2) = (acos(XYZ(:,3)./tmp));
D(:,2) = (atan2(sqrt(sum(XYZ(:,1:2).^2,2)),XYZ(:,3)));
D(:,3) = tmp;

