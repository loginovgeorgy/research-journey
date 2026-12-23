function [XYZ] = C_ang2dec(Data)

Azimuth = Data(:,1);
Polar = Data(:,2);
D = Data(:,3);


XYZ(:,1) = D.*sin(Polar).*cos(Azimuth);
XYZ(:,2) = D.*sin(Polar).*sin(Azimuth);
XYZ(:,3) = D.*cos(Polar);