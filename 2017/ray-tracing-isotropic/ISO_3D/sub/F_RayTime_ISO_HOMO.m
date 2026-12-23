function [time,Ray,dRay] = F_RayTime_ISO_HOMO(jSou,jRec,Vel)
time = sqrt(sum((jSou - jRec).^2))/Vel;
Ray = [jSou;jRec];
dRay = [];
