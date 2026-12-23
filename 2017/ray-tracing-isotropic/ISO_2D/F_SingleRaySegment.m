function [X0,jBound,jLays,TimeFunc] = F_SingleRaySegment(varargin)
jLays = 1;jBound = [];X0 = [];
TimeFunc = @(jSou,jRec,Vel,X0,jBound,options) F_RayTime_ISO_HOMO(jSou,jRec,Vel);