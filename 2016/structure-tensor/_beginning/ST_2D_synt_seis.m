clear variables
close all;
[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));
%%%%%%
nx=10;
nt=512;
dt = .002;
vel = 1000;
gsr = 2;
sigma = 5;
wsize = 100;

x = linspace(0,100,nx);
dx = x(2)-x(1);


%%%%% signal properties
alpha = 100;             % bandwidth factor
beta = .5;              % symmetry coefficient (-1,1)
f = 50;                 % central frequency
gamma = 40;             % attenuation
tau = nt*dt/2;          % origin time

pxy0 = [1 0];
pxy0 = pxy0/norm(pxy0);
r = sqrt((x.^2+0^2));
traveltime = (r./vel)';
t0 = traveltime - min(traveltime) + tau;
t0 =  repmat((0:nt-1)*dt,nx,1)' - repmat(t0,1,nt)' ;
f = single(exp(-alpha*(1-beta*tanh(t0)).*(t0.^2)).*cos(f*t0+gamma*t0.^2));

%%
%%%%%% Calculate tensor through Gradient
[dfdx,dfdt] = gradient(f,dx,dt);

dfdx = F_GaussSmoothing2D(dfdx,gsr);
dfdt = F_GaussSmoothing2D(dfdt,gsr);
T1(:,1) = mean(dfdx.*dfdx,2);
T1(:,2) = mean(dfdt.*dfdt,2);
T1(:,3) = mean(dfdx.*dfdt,2);

T1 = F_GaussSmoothing1D(T1,sigma,wsize);

%%%%%% Calculate directions for all nodes
UU = nan(1,nt);
VV = nan(1,nt);
Value1 = nan(1,nt);
Value2 = nan(1,nt);
Trace_T1 = zeros(nt,1);
Trace_00 = zeros(nt,1);
Data = reshape(f,[],1);
%%
figure('color',[1 1 1],'position',[9          66        1907         911]);
AXES(1) = axes('Units','Pixels','position',[80 80 800 800],'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[900 80 240 800],'nextplot','add');
AXES(3) = axes('Units','Pixels','position',[1150 80 240 800],'nextplot','add');
AXES(4) = axes('Units','Pixels','position',[1400 80 240 800],'nextplot','add');
AXES(5) = axes('Units','Pixels','position',[1650 80 240 800],'nextplot','add');
%%
imagesc(1:nx,1:nt,f,'Parent',AXES(1)); colormap(gray);hold on;
ytick = get(AXES(1),'ytick');
Plotfrec = 16;
for jt = 1:nt
    
    tmpm = [T1(jt,1) T1(jt,3);T1(jt,3) T1(jt,2)];
    %     [vec,valu] = eig(tmpm);
    [~,valu,vec] = svd(tmpm);
    [~,ind] = max([valu(1,1) valu(2,2)]);
    valu =  sort([valu(1,1); valu(2,2);],'descend');
    Value1(:,jt) = valu(1);Value2(:,jt) = valu(2);
    
%     if vec(2,ind)<0
%         vec(1:2,ind) = -vec(1:2,ind);
%     end
    
    UU(jt) = vec(1,ind);VV(jt) = vec(2,ind);
    K1 = (-vec(1,ind)/vec(2,ind));
    
    t = x*K1;
    
    cols = 1:nx;
    rows = round(t/dt)+jt;
    ind1 = find(rows>0 & rows<nt+1);
    rows = rows(ind1);
    cols = cols(ind1);
    
    indexes = (cols-1)*nt+rows;
    Trace_T1(jt) = sum(Data(indexes));
    
    %%%%%%%%% Summation with K0
    t = x./vel;
    cols = 1:nx;
    rows = round(t/dt)+jt;
    ind1 = find(rows>0 & rows<nt+1);
    rows = rows(ind1);
    cols = cols(ind1);
    
    indexes = (cols-1)*nt+rows;
    Trace_00(jt) = sum(Data(indexes));
end

plot(AXES(2),Trace_T1,1:nt,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(3),Value1,1:nt,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(4),Value2,1:nt,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(2),Trace_00,1:nt,'Color',[0 1 0],'linewidth',.1)

px = -UU./VV;
py = sqrt(vel-px.^2);
% angle = atan2(py,px)*180/pi;
% plot(AXES(5),angle,1:nt,'Color',[0 1 0],'linewidth',1)
plot(AXES(5),px.^2,1:nt,'Color',[0 1 0],'linewidth',.1)
plot(AXES(5),[1/vel^2 1/vel^2],[1 nt],'Color',[1 0 0],'linewidth',.1)
% set(AXES(5),'xlim',[-2000 2000]);
% set(AXES,'ydir','normal','fontsize',15,'ytick',ytick,'ylim',[1 nx2])
set(AXES,'ydir','normal','fontsize',15,'ylim',[1 nt],'box','on')
set(AXES(2:end),'ytick',1:16:nt,'yticklabel',[],'Xgrid','on','Ygrid','on')

xlabel(AXES(1),'Sample');ylabel(AXES(1),'Sample')
xlabel(AXES(1),'Sample');ylabel(AXES(1),'Sample')
title(AXES(2),'Stack')
title(AXES(3),'\lambda_1')
title(AXES(4),'\lambda_2')
title(AXES(5),'Incline angle')


%%
p0 = atan2(0,x);
px0 = sin(p0)/vel;
py0 = cos(p0)/vel;

px = -UU(308)./VV(308);
py = sqrt(1/vel^2-px.^2);
v1 = [px py];
v1 = v1/norm(v1);
figure;
plot(px0,'k');hold on;
plot(py0,'r');hold on;
plot([1 nx],[px px],'.-.k')
plot([1 nx],[py py],'.-.r')
plot([1 nx],(traveltime(4)-traveltime(3))/dx*[1 1],'--b')
% % style = hgexport('factorystyle'); 
% % style.Bounds = 'tight'; 
% % hgexport(gcf,'-clipboard',style,'applystyle',true);
% % print -dbitmap  -clipboard