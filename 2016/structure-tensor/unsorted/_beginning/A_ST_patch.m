clear variables;close all
sigma = 20;
ny = 4;
nt = 2000;
nx = 12;
np = 40;
jp = 16;
% jp = 2;

load('00002836.mat');

traces = triggerST.traces(1:nt,(jp-1)*nx*ny + 1:(jp)*nx*ny);
receiverCoordinates = triggerST.receiverCoordinates;
eventDetectionTime = triggerST.eventDetectionTime;

vel = 12500*.3048;
dt = .002;

xRecUV = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);

[Stack,SPlane,lambda1,lambda2,lambda3,dX,dY,dT] = F_Stensor(traces,nx,ny,nt,dt,xRecUV,sigma);
velxy = .3048./sqrt((-dX./dT).^2 + (-dY./dT).^2);

tmp_timecurve = eventDetectionTime((jp-1)*nx*ny + 1:(jp)*nx*ny);
[~,~,~,~,~,~,xRecXY] = F_uv2xy(xRecUV,nx,ny);
iTau0 = F_GetInterpTau0(xRecXY,tmp_timecurve,nx,ny);
timecurve = round((tmp_timecurve - iTau0)/dt);
Stack2 = zeros(nt,1);
for k = 1:48
    tmp = reshape(traces(:,k),[],1);
    tmp = circshift(tmp,-timecurve(k));
    Stack2 = tmp + Stack2;
end
Stack2(1:abs(min(timecurve))) = 0;
Stack2(end - abs(max(timecurve))+1:end) = 0;

A_PlotStensorResults(traces,nt,nx,ny,...
    Stack,Stack2,lambda1,lambda2,lambda3,velxy,'(p_x^2 + p_y^2)^{-0.5}',vel,round(SPlane/dt),16)


