clear variables
close all;

% Propertries

K = 1;
nx = K*12;
ny = K*4;
np = 40;


vel = 3; % velocity
freq = 30;
sigma = 100;
% % 
nt = 512;
dt = .002;time = (0:(nt-1))*dt;
xline = linspace(0,.135,nx);
yline = linspace(0,.110,ny);
% nt = 512;
% xline = linspace(0,1,nx);
% yline = linspace(0,1,ny);
% time = linspace(0,1,nt);dt = time(2)-time(1);


[xx, yy] = ndgrid(xline,yline);
RXY = [xx(:) yy(:) zeros(nx*ny,1)];
%%%%%% Generate synthetic Data


PHI = ([0 89]);
THETA = ([0:.5:60]);
nphi = length(PHI);
nthe= length(THETA);
STACK = zeros(nt,nphi,nthe);
TTIME = zeros(nx*ny,nphi,nthe);
veluv = zeros(nt,nphi,nthe);
STTIME = zeros(nx*ny,nphi,nthe);
V0 = zeros(nphi,nthe);
VS = zeros(nphi,nthe);
DA = zeros(nphi,nthe);
Ddot = zeros(nphi,nthe);
dtimex = zeros(nphi,nthe);
dtimey = zeros(nphi,nthe);
TRACES = zeros(nt,nx*ny,nphi,nthe);
for jph = 1:length(PHI)
    phi = PHI(jph);
    for jth = 1:length(THETA)
        theta = THETA(jth);
        
%         n = [cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
%         TrTime0 = (-RXY(:,1)*n(1)/n(3)-RXY(:,2)*n(2)/n(3));
%         vt = n;
%         tau0 = 2;
%         
        
        Sou = mean(RXY) + 4000*[cos(phi*pi/180)*sin(theta*pi/180) sin(phi*pi/180)*sin(theta*pi/180) cos(theta*pi/180)];
        TrTime0 = sqrt(sum((RXY-repmat(Sou,nx*ny,1)).^2,2))./vel;
        vx = [RXY(nx,1),RXY(nx,2),TrTime0(nx)] - [RXY(1,1),RXY(1,2),TrTime0(1)];
        vy = [RXY((ny-1)*nx+1,1),RXY((ny-1)*nx+1,2),TrTime0((ny-1)*nx+1)] - [RXY(1,1),RXY(1,2),TrTime0(1)];
        vx = vx/norm(vx);vy = vy/norm(vy);
        vt = cross(vx,vy);
        tau0 = 2;

        TrTime0 = TrTime0 - median(TrTime0) + nt*dt/tau0;
        

        TIME = repmat(reshape(time,[],1),1,nx*ny);
        T0 = TIME-repmat(reshape(TrTime0,1,[]),nt,1);
        F1 = TIME>=repmat(reshape(TrTime0,1,[]),nt,1);
        F2 = TIME<=repmat(reshape(TrTime0+4/freq,1,[]),nt,1);
        PatchTraces = sin(T0*pi*2*freq).*F1.*F2;
        PatchTraces = PatchTraces + rand(size(PatchTraces))*max(abs(PatchTraces(:)))*.01;
        
        
        
        TRACES(:,:,jph,jth) = PatchTraces;
        [PatchStack,lam1,lam2,lam3,dX,dY,dT,PatchStackPlane] =...
            F_getPatchStack(PatchTraces,RXY,nx,ny,nt,dt,sigma);
        [~,iml] = max(lam1);
%         iml = round(nt/4);
        Px_uv = (-dX./dT);
        Py_uv = (-dY./dT);
        veluv(:,jph,jth) = 1./sqrt(Px_uv.^2 + Py_uv.^2);
        STACK(:,jph,jth) = PatchStack;
        TTIME(:,jph,jth) = TrTime0;
        STTIME(:,jph,jth) = PatchStackPlane(iml,:);
        vst =[dX(iml),dY(iml),dT(iml)];
        [~,b] = cart2sph(vt(1),vt(2),vt(3));
        V0(jph,jth) = pi/2-b;
        [~,b] = cart2sph(vst(1),vst(2),vst(3));
        VS(jph,jth) = pi/2-abs(b);
        DA(jph,jth) = acos(dot(vst,vt)/(norm(vst)*norm(vt)));
        Ddot(jph,jth) = sqrt(sum((vt/norm(vt)).*(vst/norm(vst))));
        dtimex(jph,jth) = (abs(TrTime0(2)-TrTime0(1)));
        dtimey(jph,jth) = (abs(TrTime0(nx+1)-TrTime0(1)));
    end
end
%%
PatchStackMO = zeros(size(PatchStack));
timecurve = round((TrTime0 - median(TrTime0))/dt);
for k = 1:48
    tmp = reshape(PatchTraces(:,k),[],1);
    tmp = circshift(tmp,-round(timecurve(k)));
    PatchStackMO = tmp + PatchStackMO;
end
%%
% 
% close all
% figure;
% dper = round(((1/freq)/2)/dt);
% hold on;
% plot(THETA,DA(1,:)*180/pi,'r')
% plot(THETA,DA(2,:)*180/pi,'k')
% jj = find((dtimex(1,:)-dper)>0,1,'first');
% if~isempty(jj)
% plot(THETA(jj)*[1 1],[0 90],'.-.r');
% end
% if~isempty(jj)
% jj = find((dtimey(2,:)-dper)>0,1,'first');
% plot(THETA(jj)*[1 1],[0 90],'.-.k');
% end
% axis tight


% %%%%%% проверка определения алиасинга
% figure;
% dper = (((1/freq)/2));
% subplot(221)
% hold on;
% % plot(V0(1,:)*180/pi,DA(1,:)*180/pi,'r')
% % plot(V0(1,:)*180/pi,VS(1,:)*180/pi,'r')
% jj = find((dtimex(1,:)-dper)>0,1,'first');
% if~isempty(jj)
% plot(THETA(jj)*[1 1],[0 max(DA(:)*180/pi)],'.-.r');
% end
% 
% subplot(222)
% hold on;
% plot(V0(2,:)*180/pi,DA(2,:)*180/pi,'k')
% % plot(V0(2,:)*180/pi,VS(2,:)*180/pi,'r')
% jj = find((dtimey(2,:)-dper)>0,1,'first');
% if~isempty(jj)
% plot(THETA(jj)*[1 1],[0 max(DA(:)*180/pi)],'.-.k');
% end
% set(gca,'xtick',THETA(1):2:THETA(end));
% axis tight
% 
% subplot(223)
% F3 = squeeze(TRACES(:,[1 2],1,:));
% F4 = reshape(F3,nt,[]);
% % F4(F4>0)=1;F4(F4<0)=-1;
% imagesc(1:size(F3,2)*size(F3,3),time,F4);hold on;
% colormap(seismic);
% for k=1:nthe
%     plot(((k-1)*size(F3,2)+.5)*[1 1],[0 nt-1],'k')
% end
% set(gca,'xtick',(.5+size(F3,2)/2):(size(F3,2)):size(F3,2)*size(F3,3));
% set(gca,'xticklabel',THETA);
% set(gca,'ylim',min(median(squeeze(TTIME(:,2,:))))+[-2/freq 6/freq]);
% 
% subplot(224)
% F3 = squeeze(TRACES(:,[1 nx+1],2,:));
% F4 = reshape(F3,nt,[]);
% % F4(F4>0)=1;F4(F4<0)=-1;
% imagesc(1:size(F3,2)*size(F3,3),time,F4);hold on;
% for k=1:nthe
%     plot(((k-1)*size(F3,2)+.5)*[1 1],[0 nt-1],'k')
% end
% set(gca,'xtick',(.5+size(F3,2)/2):(size(F3,2)):size(F3,2)*size(F3,3));
% set(gca,'xticklabel',THETA);
% set(gca,'ylim',min(median(squeeze(TTIME(:,2,:))))+[-2/freq 6/freq]);
% %%%%%% end проверка определения алиасинга

%%%%%%% проверка суммирования
close all
figure('units','centimeters','color',[1 1 1],'position',[0 0 25 19]);

AXES(1) = axes('Units','centimeters','position',[2 2.5 10 6.5],...
    'nextplot','add','box','on');
AXES(2) = axes('Units','centimeters','position',[2 11.5 10 6.5],...
    'nextplot','add','box','on');
AXES(3) = axes('Units','centimeters','position',[14 2.5 10 6.5],...
    'nextplot','add','box','on');
AXES(4) = axes('Units','centimeters','position',[14 11.5 10 6.5],...
    'nextplot','add','box','on');

style = hgexport('factorystyle');
style.Bounds = 'tight'; 
% hgexport(gcf,'-clipboard',style,'applystyle',true);
% print -dmeta

dper = (((1/freq)/2));

dat1 = DA(1,:)*180/pi;
dat1(dat1>90) = dat1(dat1>90)-90;
plot(AXES(2),V0(1,:)*180/pi,dat1,'k')
jj1 = find((dtimex(1,:)-dper)>0,1,'first');


dat2 = DA(2,:)*180/pi;
dat2(dat2>90) = dat2(dat2>90)-90;
plot(AXES(4),V0(1,:)*180/pi,dat2,'r')
jj = find((dtimey(2,:)-dper)>0,1,'first');
if~isempty(jj)
plot(AXES(4),round(V0(1,jj)*[1 1]*180/pi),[0 max([dat1(:);dat2(:)])],'.-.r','linewidth',3);
end
if~isempty(jj1)
plot(AXES(2),round(V0(1,jj1)*[1 1]*180/pi),round([0 max([dat1(:);dat2(:)])]),'.-.k','linewidth',3);
end
axis(AXES([2 4]),'tight')
% set(AXES,'xtick',10:10:60,'xlim',[1 60]);
set(AXES,'xtick',2:2:16,'xlim',[1 16]);


imagesc(V0(1,:)*180/pi,time,squeeze(STACK(:,1,:)),'Parent',AXES(1));hold on;

% plot(THETA,median(squeeze(TTIME(:,1,:))),'r','linewidth',.5);
% set(gca,'xtick',squeeze(V0(1,1))*180/pi:2:squeeze(V0(1,end))*180/pi);
imagesc(V0(1,:)*180/pi,time,squeeze(STACK(:,2,:)),'Parent',AXES(3));hold on;
colormap(seismic)
set(AXES([1 3]),'ydir','normal',...
    'ylim',min(median(squeeze(TTIME(:,2,:))))+[-2/freq 6/freq],...
    'ytick',.5:.1:.7)

lim=axis(AXES(3));

% for ax=[1 3]
% plot(AXES(ax),[lim(1) lim(1)],[lim(3) lim(4)],'color',[0 0 0])
% plot(AXES(ax),[lim(2) lim(2)],[lim(3) lim(4)],'color',[0 0 0])
% plot(AXES(ax),[lim(1) lim(2)],[lim(3) lim(3)],'color',[0 0 0])
% plot(AXES(ax),[lim(1) lim(2)],[lim(4) lim(4)],'color',[0 0 0])
% end
% set(AXES,'xlim',[lim(1:2)]-)
% axis(AXES(1),'tight')
grid(AXES(1),'on');
grid(AXES(2),'on');
grid(AXES(3),'on');
grid(AXES(4),'on');
% set(gcf,'units','normalized');
% set(AXES,'fontname','Arial','fontsize',16,'units','normalized')
set(AXES,'fontname','Arial','fontsize',16)
% title(AXES(1),'Суммотрассы')
% xlabel(AXES(1),'Наклон нормали, ^o')
% ylabel(AXES(1),'Время, с')
% xlabel(AXES(3),'Наклон нормали, ^o')
% ylabel(AXES(3),'Время, с')
% 
% ylabel(AXES(2),'Отклонение, ^o')
% xlabel(AXES(2),'Наклон нормали, ^o')
% ylabel(AXES(4),'Отклонение, ^o')
% xlabel(AXES(4),'Наклон нормали, ^o')

xlabel(AXES(1),'Inclination, ^o')
ylabel(AXES(1),'Time, s')
xlabel(AXES(3),'Inclination, ^o')
ylabel(AXES(3),'Time, s')

ylabel(AXES(2),'Misfit, ^o')
xlabel(AXES(2),'Inclination, ^o')
ylabel(AXES(4),'Misfit, ^o')
xlabel(AXES(4),'Inclination, ^o')
%%%%%%% end суммирования
%%
% figure;
% plot(squeeze(V0(1,:,1)),squeeze(V0(1,:,3)),'*r','markerfacecolor','r','markersize',10)
% hold on;
% plot(squeeze(VS(1,:,1)),squeeze(VS(1,:,3)),'ob','markerfacecolor','b','markersize',5)
% axis equal tight
% %%
% figure
% A = (VS(:,:,1)-V0(:,:,1)).^2+(VS(:,:,2)-V0(:,:,2)).^2;%+(VS(:,:,3)-V0(:,:,3)).^2;
% subplot(131)
% plot(THETA,(A(1,:)),'r');hold on;
% plot(THETA,(A(2,:)),'k');
% legend('0','90')
% axis tight
% subplot(132)
% imagesc(THETA,time,squeeze(STACK(:,1,:)));hold on;
% plot(THETA,median(squeeze(TTIME(:,1,:))),'r','linewidth',2);
% title(sprintf('%d',PHI(1)))
% axis tight;
% set(gca,'ydir','normal')
% subplot(133)
% imagesc(THETA,time,squeeze(STACK(:,2,:)));hold on;
% plot(THETA,median(squeeze(TTIME(:,2,:))),'k','linewidth',2);
% title(sprintf('%d',PHI(2)));
% set(gca,'ydir','normal')
% 
% figure;
% FI1 = squeeze(TRACES(:,:,1,end));
% FI2 = squeeze(TRACES(:,:,2,end));
% TT01 = squeeze(TTIME(:,1,end));
% TT02 = squeeze(TTIME(:,2,end));
% ST01 = squeeze(STTIME(:,1,end));
% ST02 = squeeze(STTIME(:,2,end));
% subplot(231);
% imagesc(1:nx*ny,time,FI1);hold on;
% set(gca,'ydir','normal')
% plot(TT01,'r')
% plot(ST01-min(ST01)+min(TT01),'b')
% title('0')
% subplot(232);
% f = permute(reshape(FI1,[],nx,ny),[1 3 2]);
% tt2 = permute(reshape(TT01,nx,ny),[2 1]);
% tt0 = permute(reshape(ST01-min(ST01)+min(TT01),nx,ny),[2 1]);
% imagesc(1:nx*ny,time,reshape(f,[],ny*nx));hold on;
% plot(tt2(:),'r');plot(tt0(:),'b')
% set(gca,'ydir','normal')
% subplot(233);
% plot(PatchStackMO,time,'b');hold on;
% plot(squeeze(STACK(:,1,end)),time,'r')
% plot(max(squeeze(STACK(:,1,end)))*[-1 1],min(TT01)*[1 1],'k');
% axis tight
% 
% subplot(234);
% imagesc(1:nx*ny,time,FI2);hold on;
% set(gca,'ydir','normal')
% plot(TT02,'r')
% plot(ST02-min(ST02)+min(TT02),'b')
% title('90')
% subplot(235);
% f = permute(reshape(FI2,[],nx,ny),[1 3 2]);
% tt2 = permute(reshape(TT02,nx,ny),[2 1]);
% tt0 = permute(reshape(ST02-min(ST02)+min(TT02),nx,ny),[2 1]);
% imagesc(1:nx*ny,time,reshape(f,[],ny*nx));hold on;
% plot(tt2(:),'r');plot(tt0(:),'b')
% set(gca,'ydir','normal')
% subplot(236);
% plot(PatchStackMO,time,'b');hold on;
% plot(squeeze(STACK(:,2,end)),time,'r')
% plot(max(squeeze(STACK(:,2,end)))*[-1 1],min(TT02)*[1 1],'k');
% axis tight
%%
% % Func2Plot = @(x) repmat(1:size(x,2),size(x,1),1) + x./repmat(max(abs(x)),size(x,1),1)/3;
% % % Func2Plot = @(x) repmat(1:size(x,2),size(x,1),1) + x./max(abs(x(:)))/2;
% % figure;
% % % F3 = squeeze(TRACES(:,[1 13 25 37],2,:));
% % subplot(311)
% % F4 = squeeze(STACK(:,1,:));
% % % F4(F4>eps)=1;F4(F4<eps)=-1;
% % imagesc(THETA,time,F4);
% % % set(gca,'ylim',[.75 .95])
% % % set(gca,'ylim',[.5 .65])
% % set(gca,'xtick',THETA);
% % subplot(312)
% % plot(THETA,DA(1,:),'k');axis tight
% % subplot(313)
% % % F3 = squeeze(TRACES(:,[1 13 25 37],2,:));
% % F3 = squeeze(TRACES(:,[1 2],1,:));
% % F4 = reshape(F3,nt,[]);
% % F4(F4>0)=1;F4(F4<0)=-1;
% % imagesc(1:size(F3,2)*size(F3,3),time,F4);hold on;
% % % dth=THETA(2)-THETA(1);
% % % plot(Func2Plot(reshape(F3,nt,[])),time,'k');hold on;
% % % imagesc(squeeze(F3(:,1,:)-F3(:,2,:)));hold on;
% % for k=1:nthe
% %     plot(((k-1)*size(F3,2)+.5)*[1 1],[0 nt-1],'k')
% % end
% % set(gca,'xtick',(.5+size(F3,2)/2):(size(F3,2)):size(F3,2)*size(F3,3));
% % set(gca,'xticklabel',THETA);
% % % set(gca,'ytick',0:1/freq:(nt-1)*dt)
% % grid on;
% plot()
% save('test_fulltest_60_4000','STACK','TTIME','STTIME','VS','V0','veluv','Ddot','DA');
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

