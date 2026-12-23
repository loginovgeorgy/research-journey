clear variables
close all;
[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));

%%%%%%
load('00002349.mat');
receiverCoordinates(:,1) = receiverCoordinates(:,1) - mean(receiverCoordinates(:,1));
receiverCoordinates(:,2) = receiverCoordinates(:,2) - mean(receiverCoordinates(:,2));
% Propertries
sigma = 200;
nx = 12;
ny = 4;
np = 40;
dt = .002;
nt = 800;
vel = 12500*.3048; % effective velocity



% patch number
jp = 21;

f = traces(1:nt,(jp-1)*nx*ny+1:(jp)*nx*ny);
tmp_timecurve = eventDetectionTime((jp-1)*nx*ny + 1:(jp)*nx*ny);
xRecUV = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
[~,~,~,~,~,~,xRecXY] = F_uv2xy(xRecUV,nx,ny);

xx0 = mean(xRecUV(:,1));
yy0 = mean(xRecUV(:,2));

%%% 
eventGrid = [4000 4000 10000;-4000 4000 10000;4000 -4000 10000;-4000 -4000 10000;];
r = eventGrid - repmat([xx0 yy0 0],4,1);
r = r./repmat(sqrt(sum(r.^2,2)),1,3);
veleff = max(vel./sqrt(sum(r(:,1:2).^2,2)));
%%%%%% Calculate Structure Tensor 4 Patch (u,v)
[Stack_ST,SPlane,lambda1,lambda2,lambda3,dX,dY,dT] = F_Stensor4Patch(f,nx,ny,nt,dt,xRecUV,sigma);
%%%%%% Calculate Px(u,v), Py(u,v)
Px_uv = (-dX./dT);
Py_uv = (-dY./dT);
veluv = .3048./sqrt(Px_uv.^2 + Py_uv.^2);

%%%%%% Calculate Moveout Stack
%%% Flatten Moveout to the middle of Patch
iTau0 = F_GetInterpTau0(xRecXY,tmp_timecurve,nx,ny);
timecurve = round((tmp_timecurve - iTau0)/dt);
Stack_MO = zeros(nt,1);
for k = 1:48
    tmp = reshape(f(:,k),[],1);
    tmp = circshift(tmp,-timecurve(k));
    Stack_MO = tmp + Stack_MO;
end
Stack_MO(1:abs(min(timecurve))) = 0;
Stack_MO(end - abs(max(timecurve))+1:end) = 0;

%%%%%% Plot results
F_PlotStensorResults(f,nt,nx,ny,...
    Stack_ST,Stack_MO,lambda1,lambda2,lambda3,...
    veluv,'(p_x^2 + p_y^2)^{-0.5}',veleff,round(SPlane/dt))

% round(SPlane/dt)
% %%%%%% Plot xRecUV, xRecXY
% figure('color',[1 1 1])
% plot(xRecUV(:,1),xRecUV(:,2),'^k');hold on
% plot(xRecXY(:,1),xRecXY(:,2),'^r');
% legend('xRec(u,v)','xRec(x,y)');
% grid on;