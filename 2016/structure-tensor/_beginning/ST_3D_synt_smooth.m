clear variables
close all;

[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));
%%%%%%
% nz = 512;
% nx = 12;
% NSR = 100;
% rec(:,:,1) = ([0+ linspace(0,100,nx); 0+ .4*linspace(0,100,nx); zeros(1,nx)]');
% rec(:,:,2) = ([10+linspace(0,100,nx); 10+.4*linspace(0,100,nx); zeros(1,nx)]');
% rec(:,:,3) = ([20+linspace(0,100,nx); 20+.4*linspace(0,100,nx); zeros(1,nx)]');
% rec(:,:,4) = ([30+linspace(0,100,nx); 30+.4*linspace(0,100,nx); zeros(1,nx)]');
% 
% ny = size(rec,3);
% RecX = reshape(permute(rec,[1 3 2]),[],3);
% 
% 
% [zz,f,timecurve,dt] = Gen_SData(nz,RecX(:,1),RecX(:,2),zeros(nx*ny,1),[200 0 0]);
% f=f/max(abs(f(:))); 
% f = reshape(f,nz,nx,ny);
nx=256;
nz=256;
ny = 4;
gsr = 2;
sigma = 5;
wsize = 40;

xx = (-nx/2:nx/2-1)/nx;
zz = (-nz/2:nz/2-1)/nz;
yy = 1:ny;
dx = xx(2)-xx(1);
dz = zz(2)-zz(1);
dy = 1;
[X1,X2]=meshgrid(xx, zz);


omega=10;decay=200;
NSR = 0;

angles=2;am=1;K0 = -tan(angles*pi/180);
xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);

f = am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
noize = randn(size(f));
noize = noize/max(abs(noize(:)));

f = f + .2*noize;
% angles=40;am=.5;
% xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
% xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
% 
% f = f + am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
% 
% f=f/abs(max(f(:))); f=f+randn(size(f))*(NSR/100);



[xr,yr] = ndgrid(xx,yy);
timecurve = xr(:)*K0;
iTau0 = F_GetInterpTau0([xr(:),yr(:)],timecurve,nx,ny);
timecurve = round((timecurve - iTau0)/dz);

f0 = f;
for k = 1:ny
    f(:,:,k) = circshift(f0,-10*k);
end

%%%%%% Calculate tensor through Gradient
[dfdx1,dfdx2,dfdx3] = gradient(f,dx,dz,dy);
% imagesc(squeeze(dfdx2(:,:,2)))
% for k = 1:ny
%     dfdx1(:,:,k) = F_GaussSmoothing2D(dfdx1(:,:,k),gsr);
%     dfdx2(:,:,k) = F_GaussSmoothing2D(dfdx2(:,:,k),gsr);
%     dfdx3(:,:,k) = F_GaussSmoothing2D(dfdx3(:,:,k),gsr);
% end

dfdx1 = squeeze(mean(dfdx1,3));
dfdx2 = squeeze(mean(dfdx2,3));
dfdx3 = squeeze(mean(dfdx3,3));
T(:,1)=mean(dfdx1.*dfdx1,2);
T(:,2)=mean(dfdx1.*dfdx2,2);
T(:,3)=mean(dfdx1.*dfdx3,2);
T(:,4)=mean(dfdx2.*dfdx2,2);
T(:,5)=mean(dfdx2.*dfdx3,2);
T(:,6)=mean(dfdx3.*dfdx3,2);

windowSize = 50;
b = (1/windowSize)*ones(1,windowSize);
T = filter(b,1,T);
% T = F_GaussSmoothing1D(T,sigma,wsize);
%%%%%% Calculate directions for all nodes
evec_T1 = nan(3,nz);
eval_T1 = nan(3,nz);
Misfit = nan(1,nz);
Trace_T1 = zeros(nz,1);
Trace_00 = zeros(nz,1);
Data = reshape(f,[],1);
f2 = reshape(f,nz,[]);
f2 = f2(:);
%%

figure('color',[1 1 1],'position',[9 66 1907 911]);
AXES(1) = axes('Units','Pixels','position',[80 80 800 800],'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[900 80 240 800],'nextplot','add');
AXES(3) = axes('Units','Pixels','position',[1150 80 240 800],'nextplot','add');
AXES(4) = axes('Units','Pixels','position',[1400 80 240 800],'nextplot','add');
AXES(5) = axes('Units','Pixels','position',[1650 80 240 800],'nextplot','add');

imagesc((0:nx*ny-1)*dx,zz,reshape(f,nz,[]),'Parent',AXES(1)); colormap(gray);hold on;
ytick = get(AXES(1),'ytick');
Plotfrec = 16;

X1X3 = [repmat(reshape(xx,[],1),ny,1) reshape(repmat(reshape(yy,1,[]),nx,1),[],1)]; 
nX1X2 = [repmat(reshape(1:nx,[],1),ny,1) reshape(repmat(reshape(1:ny,1,[]),nx,1),[],1)]; 
angle = zeros(nz,1);
for jx2 = 1:nz
    
    %%% "Gradient" tensor
    tmpm = [
        T(jx2,1) T(jx2,2) T(jx2,3);...
        T(jx2,2) T(jx2,4) T(jx2,5);...
        T(jx2,3) T(jx2,5) T(jx2,6)];
%     [~,val,V] = svd(tmpm);
    [vec,val] = eig(tmpm);
    [~,ind] = max([val(1,1) val(2,2) val(3,3)]);
    eval_T1(:,jx2) = sort([val(1,1); val(2,2); val(3,3)],'descend');
    
    if vec(2,ind)<0
        vec(1:3,ind) = -vec(1:3,ind);
    end
    
    evec_T1(:,jx2) = vec(1:3,ind);
    
    t = -vec(1,ind)*(X1X3(:,1)-mean(X1X3(:,1)))/vec(2,ind)...
        -vec(3,ind)*(X1X3(:,2)-mean(X1X3(:,2)))/vec(2,ind);
    
    
%     t = t- min(t);
    rows = round(t/dz)+jx2;
    ind1 = find(rows>0 & rows<nz);
    rows = rows(ind1);
    cols = nX1X2(ind1,1);
    slic = nX1X2(ind1,2);
    
    indexes = (slic-1)*nx*nz + (cols-1)*nz+rows;
    indexes1 = timecurve' + (0:nx*ny-1)*nz + jx2;
    
    chang = acos(vec(2,ind)./sqrt(vec(2,ind).^2+vec(3,ind).^2+vec(1,ind).^2))*180/pi;
    if  chang>10 && chang<=20
    Trace_T1(jx2) = sum(Data(indexes));
    end
    if max(timecurve + jx2)<=nz && min(timecurve + jx2)>=1
        Trace_00(jx2) = sum(f2(indexes1));
    end
%     
angle(jx2) = acos(dot([vec(:,ind)],[0 0 1]))*180/pi;

    if mod(jx2,Plotfrec)==0 && (chang>10 && chang<=20)%&& abs(Trace_T1(jx2))>5 && jx2>=(round(222/dz)-1) && jx2<=(round(446/dz)-1)
    plot(AXES(1),(0:nx*ny-1)*dx,(timecurve)*dz,'Color',[0 1 0],'linewidth',2)
    plot(AXES(1),(0:nx*ny-1)*dx,t,'Color',[0 0 1],'linewidth',2)
%     plot(AXES(1),[0 nx1*nx3-1]*dx1,([jx2 jx2] -1)*dx2 ,'Color',[1 0 0],'linewidth',2)
    end
%     Misfit(jx2) = sum(((round(t(:)/dz) - timecurve(:))*dt).^2);
end

plot(AXES(2),Trace_T1,zz,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(3),eval_T1(1,:),zz,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(4),eval_T1(2,:),zz,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(4),eval_T1(3,:),zz,'Color',[1 0 0],'linewidth',4);hold on;

plot(AXES(2),Trace_00,zz,'Color',[0 1 0],'linewidth',2)
% plot(AXES(5),Misfit,zz,'color',[0 0 1],'linewidth',2);hold on;
xxx = reshape(evec_T1(1,:),[],1);
yyy = reshape(evec_T1(3,:),[],1);
zzz = reshape(evec_T1(2,:),[],1);
plot(AXES(2),Trace_00,zz,'Color',[0 1 0],'linewidth',3,'marker','none')
% plot(AXES(5),atan2(yyy,xxx)*180/pi,zz,'color',[0 0 1],'linewidth',2);hold on;
% plot(AXES(5),atan2(sqrt(yyy.^2+xxx.^2),zzz)*180/pi,zz,'color',[1 0 0],'linewidth',2);hold on;
% plot(AXES(5),acos(zzz./sqrt(zzz.^2+yyy.^2+xxx.^2))*180/pi,zz,'color',[0 1 0],'linewidth',2);hold on;
plot(AXES(5),angle,zz,'color',[1 0 0],'linewidth',2);hold on;
% h=legend(AXES(1),'Cartesian Domain','Fourier domain','True','Orientation','horizontal','location','bestoutside');
axis(AXES,'tight')

% set(AXES,'ydir','normal','fontsize',15,'ytick',ytick,'ylim',[1 nx2])
% set(AXES,'ydir','normal','fontsize',15,'ylim',[0 nz-1]*dz,'box','on')
% set(AXES(2:end),'ytick',zz(1:16:nz),'yticklabel',[],'Xgrid','on','Ygrid','on')
% set(AXES(5),'xlim',[0 0.1])
% 
% lmid = (nx/2)*dx;
% a1xtick = (lmid:2*lmid:((nx*ny-1)*dx));
% set(AXES(1),'xtick',a1xtick,'xticklabel',1:ny)
% xlabel(AXES(1),'Patch line');ylabel(AXES(1),'Pseudo depth, m')
title(AXES(1),['Image' '; Noise = ' num2str(NSR) '%'])
title(AXES(2),'Stack')
title(AXES(3),'\lambda_1')
title(AXES(4),'\lambda_2, \lambda_3')
title(AXES(5),'Traveltime misfit, ms')

% style = hgexport('factorystyle'); 
% style.Bounds = 'tight'; 
% hgexport(gcf,'-clipboard',style,'applystyle',true);
% print -dbitmap  -clipboard

% % axis  tight equal
% set(gca,'ydir','normal');
% set(gcf,'color',[1 1 1]);
% % xlabel('Sample')
% xlabel('X, m')
% ylabel('Depth, m')
% % ylabel('Sample')
% % pos = get(gca,'position');
% set(gca,'fontsize',15,'ydir','normal','Position',[.05    0.1100    0.3059    0.8150])
% 
% subplot(1,5,3);
% plot(Trace_T,x2,'Color',[0 0 1],'linewidth',4);hold on;
% plot(Trace_T0,x2,'Color',[0 1 0],'linewidth',.1)
% title('summation trace');
% % ylabel('Sample')
% ylabel('Depth, m')
% set(gca,'fontsize',15,'ydir','normal')
% axis tight;
% 
% subplot(1,5,4);
% % plot(valu(1,:),1:nx2,'Color',[0 0 1],'linewidth',4);hold on;
% % plot(1 - valu(1,:)./sum(valu),1:nx2,'Color',[0 0 1],'linewidth',4);hold on;
% plot(valu(1,:),x2,'Color',[0 0 1],'linewidth',4);hold on;
% ylabel('Depth, m')
% xlabel('\lambda_1')
% set(gca,'fontsize',15,'ydir','normal')
% title('evalue');
% axis tight;
% subplot(1,5,5);
% plot(valu(2,:),x2,'Color',[0 0 1],'linewidth',4);hold on;
% plot(valu(3,:),x2,'Color',[1 0 0],'linewidth',4);hold on;
% legend('\lambda_2','\lambda_3')
% title('evalue');
% % ylabel('Sample')
% ylabel('Depth, m')
% set(gca,'fontsize',15,'ydir','normal')
% axis tight;