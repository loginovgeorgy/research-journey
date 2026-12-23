clear variables
close all;

% Propertries

K = 1;
nx = K*12;
ny = K*4;
np = 40;
dt = .002;
nt = 1024;
vel = 4000; % effective velocity
freq = 60;
sigma = round((1/freq)/dt)*8;
time = (0:(nt-1))*dt;

xline = linspace(0,134,nx);
yline = linspace(0,110,ny);
[xx, yy] = ndgrid(xline,yline);
RXY = [xx(:) yy(:) zeros(nx*ny,1)];
%%%%%% Generate synthetic Data


phi = 0;
theta = 40;
Sou = mean(RXY) + 4000*[cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];

TrTime0 = sqrt(sum((RXY-repmat(Sou,nx*ny,1)).^2,2))./vel;
TrTime0 = TrTime0 - min(TrTime0) + nt*dt/2;
TIME = repmat(reshape(time,[],1),1,nx*ny);
T0 = TIME-repmat(reshape(TrTime0,1,[]),nt,1);
F1 = TIME>=repmat(reshape(TrTime0,1,[]),nt,1);
F2 = TIME<=repmat(reshape(TrTime0+4/freq,1,[]),nt,1);
PatchTraces = sin(T0*pi*2*freq).*F1.*F2;
PatchTraces = PatchTraces + rand(size(PatchTraces)).*max(abs(PatchTraces(:)))*.01;
vx = [RXY(12,1),RXY(12,2) TrTime0(12)] - [RXY(1,1),RXY(1,2),TrTime0(1)];
vy = [RXY(37,1),RXY(37,2) TrTime0(37)] - [RXY(1,1),RXY(1,2),TrTime0(1)];
vx = vx/norm(vx);vy = vy/norm(vy);
vt = cross(vx,vy);


[PatchStack,lam1,lam2,lam3,dX,dY,dT,PatchStackPlane] =...
    F_getPatchStack(PatchTraces,RXY,nx,ny,nt,dt,sigma);
[~,iml] = max(lam1);
vst = [dX(iml),dY(iml),dT(iml)];

subplot(131);
imagesc(1:nx*ny,time,PatchTraces);hold on;
plot(TrTime0,'r')
plot(PatchStackPlane(iml,:)-min(PatchStackPlane(iml,:))+min(TrTime0),'b')
set(gca,'ydir','normal')
subplot(132);
f = permute(reshape(PatchTraces,[],nx,ny),[1 3 2]);
imagesc(reshape(f,[],ny*nx));
set(gca,'ydir','normal')
subplot(133);
plot(PatchStack,time);hold on;
plot(max(PatchStack)*[-1 1],min(TrTime0)*[1 1],'r')

dot(vt,vst)
%%
% figure
% imagesc(squeeze(STACK(:,:,1)))
% figure
% imagesc(squeeze(TTIME(:,:,1))-squeeze(STTIME(:,:,1)))

% plot(RXY(:,1),RXY(:,2),'^k');hold on;
% plot([mean(RXY(:,1)) vec(1)],[mean(RXY(:,2)) vec(2)])
% axis equal
% for k = 1:48
%     tmp = reshape(PatchTraces(:,k),[],1);
%     tmp = circshift(tmp,-round(timecurve(k)));
%     PatchStackMO = tmp + PatchStackMO;
% end
% plot(PatchStackMO);hold on;
% plot(PatchStack)
% figure;
% surf(xx, yy,reshape(TrTime0,nx,ny),'facecolor','none');hold on;
% quiver3(mean(xx(:)),mean(yy(:)),mean(TrTime0),vt(1),vt(2),vt(3));
% quiver3(mean(xx(:)),mean(yy(:)),mean(TrTime0),dX(iml),dY(iml),dT(iml));

