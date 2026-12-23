clear variables;close all
% load('event_00007200_2_raw.mat');
% receiverCoordinates = receiverCoordinates'; % must be size as (noRec,3);

load('00007200.mat');
K = .3048;
% Propertries
sigma = 100;
nx = 12;
ny = 4;
np = 40;
dt = .002;
nt = 1200;
vel = 12500*K; % effective velocity

% patch number
jp = 22;

tmp_timecurve = eventDetectionTime((jp-1)*nx*ny + 1:(jp)*nx*ny);
xRecUV = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
[~,~,~,~,~,~,xRecXY] = F_uv2xy(xRecUV,nx,ny);

%%%%%% Calculate Structure Tensor 4 Patch (u,v)
f = traces(1:nt,(jp-1)*nx*ny + 1:(jp)*nx*ny);
[Stack_ST,SPlane,lambda1,lambda2,lambda3,dX,dY,dT] = F_Stensor4Patch(f,nx,ny,nt,dt,xRecUV,sigma);
%%%%%% Calculate Px(u,v), Py(u,v)
Px_uv = (-dX./dT);
Py_uv = (-dY./dT);
veluv = K./sqrt(Px_uv.^2 + Py_uv.^2);

%%%%%% Calculate Structure Tensor 4 Patch (x,y)
[~,~,~,~,~,dX,dY,dT] = F_Stensor4Patch(f,nx,ny,nt,dt,xRecXY,sigma);
%%%%%% Calculate Px(x,y), Py(x,y)
Px_xy = (-dX./dT);
Py_xy = (-dY./dT);
velxy = K./sqrt(Px_xy.^2 + Py_xy.^2);


%%%%%% Calculate Moveout Stack
%%% Flatten Moveout to the middle of Patch
iTau0 = F_GetInterpTau0([xRecXY xRecUV(:,3)],tmp_timecurve,nx,ny);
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
% Stack_MO = Stack_MO(300:500,:);
% Stack_ST = Stack_ST(300:500,:);
% f = f(300:500,:);
% nt = size(f,1);
% lambda1 = lambda1(300:500,:);
% lambda2 = lambda2(300:500,:);
% lambda3 = lambda3(300:500,:);
% veluv = veluv(300:500,:);

% F_PlotStensorResults(f,nt,nx,ny,...
%     Stack_ST,Stack_MO,lambda1,lambda2,lambda3,...
%     veluv,'(p_x^2 + p_y^2)^{-0.5}, m/s',vel,round(SPlane/dt))
% round(SPlane/dt)
% style = hgexport('factorystyle'); 
% style.Bounds = 'tight'; 
% hgexport(gcf,'-clipboard',style,'applystyle',true);
% print -dbitmap  -clipboard

%%%%%% Plot xRecUV, xRecXY
% figure('color',[1 1 1])
% plot(xRecUV(:,1),xRecUV(:,2),'^k');hold on
% plot(xRecXY(:,1),xRecXY(:,2),'^r');
% legend('xRec(u,v)','xRec(x,y)');
% grid on;