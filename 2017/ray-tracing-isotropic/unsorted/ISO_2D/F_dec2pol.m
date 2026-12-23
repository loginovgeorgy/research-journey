function [D] = F_dec2pol(XYZ)

XYZ = reshape(XYZ,[],2);
tmp = sqrt(sum(XYZ.^2,2));
XYZ = XYZ./repmat(tmp,1,2);

D(:,1) = (atan2(XYZ(:,2), XYZ(:,1)));
D(:,2) = tmp;

