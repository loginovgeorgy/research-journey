clear variables
close all;

% Propertries

K = 1;
nx = K*12;
ny = K*4;
np = 40;
dt = .002/2;
nt = 768;
vel = 400; % effective velocity
freq = 20;
sigma = round(2/freq/dt);
time = (0:(nt-1))*dt;

xline = linspace(0,134,nx);
yline = linspace(0,110,ny);
[xx, yy] = ndgrid(xline,yline);
RXY = [xx(:) yy(:) zeros(nx*ny,1)];
%%%%%% Generate synthetic Data


PHI = 225;
THETA = 0:90;
nthe= length(THETA);

STACK = zeros(nt,nthe);
TTIME = zeros(nx*ny,nthe);
STTIME = zeros(nx*ny,nthe);
V0 = zeros(3,nthe);
VS = zeros(3,nthe);
phi = PHI;
for jth = 1:length(THETA)
    theta = THETA(jth);
    
    Sou = mean(RXY) + 3000*[cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
    
    TrTime0 = sqrt(sum((RXY-repmat(Sou,nx*ny,1)).^2,2))./vel;
    TrTime0 = TrTime0 - min(TrTime0) + nt*dt/4;
    TIME = repmat(reshape(time,[],1),1,nx*ny);
    T0 = TIME-repmat(reshape(TrTime0,1,[]),nt,1);
    F1 = TIME>=repmat(reshape(TrTime0,1,[]),nt,1);
    F2 = TIME<=repmat(reshape(TrTime0+4/freq,1,[]),nt,1);
    PatchTraces = sin(T0*pi*2*freq).*F1.*F2;
    
    vx = [RXY(12,1),RXY(12,2) TrTime0(12)] - [RXY(1,1),RXY(1,2),TrTime0(1)];
    vy = [RXY(37,1),RXY(37,2) TrTime0(37)] - [RXY(1,1),RXY(1,2),TrTime0(1)];
    vx = vx/norm(vx);vy = vy/norm(vy);
    vt = cross(vx,vy);
    
    
    [PatchStack,lam1,lam2,lam3,dX,dY,dT,PatchStackPlane] =...
        F_getPatchStack(PatchTraces,RXY,nx,ny,nt,dt,sigma);
    [~,iml] = max(lam1);
    
    STACK(:,jth) = PatchStack;
    TTIME(:,jth) = TrTime0;
    STTIME(:,jth) = PatchStackPlane(iml,:);
    VS(:,jth) = [dX(iml),dY(iml),dT(iml)];
    V0(:,jth) = vt;
end
%%
figure
imagesc(STACK)
figure
imagesc((TTIME)-(STTIME))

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

