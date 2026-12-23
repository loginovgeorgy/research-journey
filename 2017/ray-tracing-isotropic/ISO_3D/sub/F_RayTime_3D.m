
function [time,ray,dray] = F_RayTime_3D(jSou,jRec,Vel,X0,jBound,options)

[XYs,time] = fminunc(@F_TimeAlongRay_3D,X0,options,jBound,jSou,jRec,Vel);
ray = [jSou;XYs F_FlatSurf(XYs,jBound);jRec];
[~,dray] = F_TimeAlongRay_3D(XYs,jBound,jSou,jRec,Vel);
end