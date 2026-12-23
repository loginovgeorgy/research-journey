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



[phi,theta]=meshgrid(0:5:90,180:240);
rho = max([xx(:); yy(:)]);
XX = rho*cos(phi*pi/180).*sin(theta*pi/180)+mean(RXY(:,1));
YY = rho*sin(phi*pi/180).*sin(theta*pi/180)+mean(RXY(:,2));
ZZ = rho*cos(theta.*pi/180);
plot(RXY(:,1),RXY(:,2),'^b','markerfacecolor','b','markersize',10);hold on
% plot3(XX(:),YY(:),ZZ(:),'pk','markerfacecolor','r','markersize',10);
% surf(XX,YY,ZZ,'edgecolor','none');colormap(seismic)
plot3(XX(:,1),YY(:,1),ZZ(:,1),'k')
plot3(XX(:,end),YY(:,end),ZZ(:,end),'k')
% plot3(XX(end,:),YY(end,:),ZZ(end,:),'k')
plot3([XX(end,1) mean(RXY(:,1))],[YY(end,1) mean(RXY(:,2))],[ZZ(end,1) 0],'k')
plot3([XX(end,end) mean(RXY(:,1))],[YY(end,end) mean(RXY(:,2))],[ZZ(end,end) 0],'k')
plot3(mean(RXY(:,1))+[0 0],mean(RXY(:,2))+[0 0],[-rho 0],'k')
axis tight equal;
grid on;
set(gca,'xticklabel',[],'yticklabel',[],'zticklabel',[])
view(60,30)
%%
clear all;close all
dt = .002/2;
nt = 256;
freq = 20;
time = (0:(nt-1))*dt;

TrTime0 = 1./[freq 2*freq freq 2*freq];
TrTime0 = TrTime0 - median(TrTime0) + .5/freq;
TIME = repmat(reshape(time,[],1),1,4);
T0 = TIME-repmat(reshape(TrTime0,1,[]),nt,1);
F1 = TIME>=repmat(reshape(TrTime0,1,[]),nt,1);
F2 = TIME<=repmat(reshape(TrTime0+4/freq,1,[]),nt,1);
PatchTraces = sin(T0*pi*2*freq).*F1.*F2;
imagesc(PatchTraces-1)
colormap(seismic)
set(gca,'xtick',[])
set(gca,'ytick',[],'box','off')
axis square
%%
clear all;close all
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

xline = linspace(0,135,nx);
yline = linspace(0,110,ny);
[xx, yy] = ndgrid(xline,yline);
RXY = [xx(:) yy(:) zeros(nx*ny,1)];

sf = 50;jr = [1 12 48 37];
subplot(121)
phi = 0;
theta = 0;
n = [cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
TrTime0 = (-(RXY(:,1)-mean(RXY(:,1)))*n(1)/n(3)-(RXY(:,2)-mean(RXY(:,2)))*n(2)/n(3));
fill3(RXY(jr,1), RXY(jr,2),TrTime0(jr),[.8 0 0],'facealpha',.5);hold on
colormap(gray)
n = n*sf;
% quiver3(mean(RXY(:,1)),mean(RXY(:,2)),mean(RXY(:,3)),n(1),n(2),n(3),'AutoScale','off','color',[0 .0 0],'linewidth',1,'MaxHeadSize',0)
quiver3(mean(RXY(:,1)),max(RXY(:,2)),mean(RXY(:,3)),n(1),n(2),n(3),...
    'AutoScale','off','color',[0 .0 0],'linewidth',1,'MaxHeadSize',.9)

phi = (30:5:90)*pi/180;
plot3(mean(RXY(:,1))+sf*cos(phi),max(RXY(:,2))+zeros(size(phi)),sf*sin(phi),'.k')
phi = 60*pi/180;
text(mean(RXY(:,1))+sf*cos(phi),max(RXY(:,2))+zeros(size(phi)),sf*sin(phi),'n','fontweight','bold',...
    'fontsize',30,'HorizontalAlignment','center','VerticalAlignment','baseline')
phi = 90*pi/180;
text(mean(RXY(:,1))+sf*cos(phi),max(RXY(:,2))+zeros(size(phi)),sf*sin(phi),'0^o','fontweight','bold',...
    'fontsize',30,'HorizontalAlignment','center','VerticalAlignment','baseline')
phi = 30*pi/180;
text(mean(RXY(:,1))+sf*cos(phi),max(RXY(:,2))+zeros(size(phi)),sf*sin(phi),'60^o','fontweight','bold',...
    'fontsize',30,'HorizontalAlignment','left','VerticalAlignment','baseline')
phi = 0;
theta = 60;
n = [cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
TrTime0 = (-(RXY(:,1)-mean(RXY(:,1)))*n(1)/n(3)-(RXY(:,2)-mean(RXY(:,2)))*n(2)/n(3));
fill3(RXY(jr,1), RXY(jr,2),TrTime0(jr),[0 0 .8],'facealpha',.5);hold on
n = n*sf;
quiver3(mean(RXY(:,1)),max(RXY(:,2)),mean(RXY(:,3)),n(1),n(2),n(3),'AutoScale','off','color',[.0 .0 0],'linewidth',1,'MaxHeadSize',0)
plot3(RXY(:,1),RXY(:,2),RXY(:,3)+min(TrTime0)-10,'^b','markerfacecolor','b','markersize',10);hold on
plot3([mean(xline) mean(RXY(:,1))],[min(RXY(:,2)) max(RXY(:,2))],[0 0],'k','linewidth',2)
axis equal tight;
grid on;
set(gca,'fontname','arial','fontsize',18,'zticklabel',[],'xticklabel',[],'yticklabel',[],...
    'ztick',[],'xtick',[],'ytick',[],'box','on','ylim',[min(RXY(:,2)) max(RXY(:,2))])
xlabel('X')
ylabel('Y')
zlabel('Z')

view(45,20)

subplot(122)
phi = 90;
theta = 0;
n = [cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
TrTime0 = (-(RXY(:,1)-mean(RXY(:,1)))*n(1)/n(3)-(RXY(:,2)-mean(RXY(:,2)))*n(2)/n(3));
fill3(RXY(jr,1), RXY(jr,2),TrTime0(jr),[.8 0 0],'facealpha',.5);hold on
n = n*sf;
quiver3(max(RXY(:,1)),mean(RXY(:,2)),mean(RXY(:,3)),n(1),n(2),n(3),...
    'AutoScale','off','color',[.0 .0 0],'linewidth',1,'MaxHeadSize',0)
phi = (30:5:90)*pi/180;

plot3(max(RXY(:,1))+zeros(size(phi)),mean(RXY(:,2))+sf*cos(phi),sf*sin(phi),'.k')
phi = 60*pi/180;
text(max(RXY(:,1)),mean(RXY(:,2))+1.1*sf*cos(phi),1.1*sf*sin(phi),'n','fontweight','bold',...
    'fontsize',30,'HorizontalAlignment','center','VerticalAlignment','baseline')
phi = 30*pi/180;
text(max(RXY(:,1)),mean(RXY(:,2))+1.1*sf*cos(phi),1.1*sf*sin(phi),'60^o','fontweight','bold',...
    'fontsize',30,'HorizontalAlignment','right','VerticalAlignment','baseline')
phi = 90*pi/180;
text(max(RXY(:,1)),mean(RXY(:,2))+1.1*sf*cos(phi),1.1*sf*sin(phi),'0^o','fontweight','bold',...
    'fontsize',30,'HorizontalAlignment','center','VerticalAlignment','baseline')
phi = 90;
theta = 60;
n = [cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
TrTime0 = (-(RXY(:,1)-mean(RXY(:,1)))*n(1)/n(3)-(RXY(:,2)-mean(RXY(:,2)))*n(2)/n(3));
fill3(RXY(jr,1), RXY(jr,2),TrTime0(jr),[0 0 .8],'facealpha',.5);hold on
n = n*sf;
quiver3(max(RXY(:,1)),mean(RXY(:,2)),mean(RXY(:,3)),n(1),n(2),n(3),'AutoScale','off','color',[.0 .0 0],'linewidth',1,'MaxHeadSize',0)
plot3(RXY(:,1),RXY(:,2),RXY(:,3)+min(TrTime0)-10,'^b','markerfacecolor','b','markersize',10);hold on
plot3([min(RXY(:,1)) max(RXY(:,1))],[mean(yline) mean(RXY(:,2))],[0 0],'k','linewidth',2)
axis equal tight;
grid on;
set(gca,'fontname','arial','fontsize',18,'zticklabel',[],'xticklabel',[],'yticklabel',[],...
    'ztick',[],'xtick',[],'ytick',[],'box','on')
xlabel('X')
ylabel('Y')
zlabel('Z')
set(gcf,'color',[1 1 1])
view(-135,20)