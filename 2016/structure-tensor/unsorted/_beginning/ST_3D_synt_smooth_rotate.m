clear variables
close all;
[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));

%%%%%%
sigma = 5;wsize = 50;gsr = 2;NSR = 0;
nx2 = 512;
nx1 = 12;
% prof = linspace(0,100,nx1);
% rec(:,:,1) = ([cos(30*pi/180)*prof; sin(30*pi/180)*prof; zeros(1,nx1)]');
% rec(:,:,2) = ([cos(30*pi/180)*prof; 10+sin(30*pi/180)*prof; zeros(1,nx1)]');
% rec(:,:,3) = ([cos(30*pi/180)*prof; 20+sin(30*pi/180)*prof; zeros(1,nx1)]');
% rec(:,:,4) = ([cos(30*pi/180)*prof; 30+sin(30*pi/180)*prof; zeros(1,nx1)]');

rec(:,:,1) = ([0+ linspace(0,100,nx1); 0+ .4*linspace(0,100,nx1); zeros(1,nx1)]');
rec(:,:,2) = ([10+linspace(0,100,nx1); 10+.4*linspace(0,100,nx1); zeros(1,nx1)]');
rec(:,:,3) = ([20+linspace(0,100,nx1); 20+.4*linspace(0,100,nx1); zeros(1,nx1)]');
rec(:,:,4) = ([30+linspace(0,100,nx1); 30+.4*linspace(0,100,nx1); zeros(1,nx1)]');

nx3 = size(rec,3);
RecV = reshape(permute(rec,[1 3 2]),[],3);
% RecV(:,1) = RecV(:,1) + 500;
% RecV(:,2) = RecV(:,2) + 400;

% [x2,f,timecurve,dt] = Gen_SData(nx2,RecV(:,1),RecV(:,2),zeros(nx1*nx3,1),[200 0 0]);
[x2,f,timecurve,dt] = Gen_SData(nx2,RecV(:,1),RecV(:,2),zeros(nx1*nx3,1),[-100 0 0]);
dx2 = x2(2)-x2(1);

f=f/max(abs(f(:))); f=f+(NSR/100)*randn(size(f));

v01 = RecV(1,1);
v03 = RecV(1,2);
RecV(:,1) = RecV(:,1) - v01;
RecV(:,2) = RecV(:,2) - v03;

ev1 = RecV(nx1,1:2) - RecV(1,1:2);
ev3 = RecV((nx3-1)*nx1+1,1:2) - RecV(1,1:2);
ev1 = reshape(ev1/norm(ev1),1,[]); 
ev3 = reshape(ev3/norm(ev3),1,[]);


AV = [ev1 0;ev3 0;0 0 1;];AX = (AV^(-1));

RecX = RecV*AX;

dv1 = sqrt(sum((RecV(2,1:2) - RecV(1,1:2)).^2));
dv3 = sqrt(sum((RecV(nx1+1,1:2) - RecV(1,1:2)).^2));

dx1 = RecX(2,1) - RecX(1,1);dx3 = RecX(nx1+1,2) - RecX(1,2);
x1 = (0:nx1-1)*dx1;x3 = (0:nx3-1)*dx3;

strace = F_STraceCalc(f,timecurve);
f = reshape(f,nx2,nx1,nx3);
%%%%%% Calculate tensor through Gradient
[tdfdx1,tdfdx2,tdfdx3] = gradient(f,dv1,dx2,dv3);
tdfdx1 = tdfdx1*ev1(1) + tdfdx3*ev1(2);
tdfdx3 = tdfdx1*ev3(1) + tdfdx3*ev3(2);

dfdx1 = zeros(nx2,nx1);dfdx2 = zeros(nx2,nx1);dfdx3 = zeros(nx2,nx1);
for k = 1:nx3
    dfdx1 = dfdx1 + F_GaussSmoothing2D(tdfdx1(:,:,k),gsr) /nx3;
    dfdx2 = dfdx2 + F_GaussSmoothing2D(tdfdx2(:,:,k),gsr) /nx3;
    dfdx3 = dfdx3 + F_GaussSmoothing2D(tdfdx3(:,:,k),gsr) /nx3;
end

T(:,1)=mean(dfdx1.*dfdx1,2);
T(:,2)=mean(dfdx1.*dfdx2,2);
T(:,3)=mean(dfdx1.*dfdx3,2);
T(:,4)=mean(dfdx2.*dfdx2,2);
T(:,5)=mean(dfdx2.*dfdx3,2);
T(:,6)=mean(dfdx3.*dfdx3,2);

T = F_GaussSmoothing1D(T,sigma,wsize);
%%%%%% Calculate directions for all nodes
evec = nan(3,nx2);
eval_T1 = nan(3,nx2);
Trace_T1 = zeros(nx2,1);
Trace_00 = zeros(nx2,1);
Data = reshape(f,[],1);
f2 = reshape(f,nx2,[]);
f2 = f2(:);
%%

figure('color',[1 1 1],'position',[9          66        1907         911]);
AXES(1) = axes('Units','Pixels','position',[80 80 800 800],'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[900 80 240 800],'nextplot','add');
AXES(3) = axes('Units','Pixels','position',[1150 80 240 800],'nextplot','add');
AXES(4) = axes('Units','Pixels','position',[1400 80 240 800],'nextplot','add');
AXES(5) = axes('Units','Pixels','position',[1650 80 240 800],'nextplot','add');

imagesc((0:nx1*nx3-1)*dx1,x2,reshape(f,nx2,[]),'Parent',AXES(1)); colormap(gray);hold on;
ytick = get(AXES(1),'ytick');
Plotfrec = 16;

X1X3 = [repmat(reshape(x1,[],1),nx3,1) reshape(repmat(reshape(x3,1,[]),nx1,1),[],1)]; 
nX1X2 = [repmat(reshape(1:nx1,[],1),nx3,1) reshape(repmat(reshape(1:nx3,1,[]),nx1,1),[],1)]; 
for jx2 = 1:nx2
    
    %%% "Gradient" tensor
    tmpm = [
        T(jx2,1) T(jx2,2) T(jx2,3);...
        T(jx2,2) T(jx2,4) T(jx2,5);...
        T(jx2,3) T(jx2,5) T(jx2,6)];
%     [~,val,V] = svd(tmpm);
    [V,val] = eig(tmpm);
    [~,ind] = max([val(1,1) val(2,2) val(3,3)]);
    
    eval_T1(:,jx2) = sort([val(1,1); val(2,2); val(3,3)],'descend');
    
    if V(2,ind)<0
        V(1:3,ind) = -V(1:3,ind);
    end
    
    evec(:,jx2) = V(1:3,ind);
    
    t = -V(1,ind)*(X1X3(:,1))/V(2,ind) - V(3,ind)*(X1X3(:,2))/V(2,ind);
    t = t-min(t);
    rows = round(t/dx2)+jx2;
    ind1 = find(rows>0 & rows<nx2);
    rows = rows(ind1);
    cols = nX1X2(ind1,1);
    slic = nX1X2(ind1,2);
    
    indexes = (slic-1)*nx1*nx2 + (cols-1)*nx2+rows;
    indexes1 = timecurve' + (0:nx1*nx3-1)*nx2 + jx2;
    %         if (valu(2,jx2)/valu(1,jx2))<.02
    Trace_T1(jx2) = sum(Data(indexes));
    if max(timecurve + jx2)<=nx2 && min(timecurve + jx2)>=1
        Trace_00(jx2) = sum(f2(indexes1));
    end
%     
    if mod(jx2,Plotfrec)==0 && abs(Trace_T1(jx2))>5 && jx2>=(round(222/dx2)-1) && jx2<=(round(446/dx2)-1)
    plot(AXES(1),(0:nx1*nx3-1)*dx1,(timecurve + jx2)*dx2,'Color',[0 1 0],'linewidth',2)
    plot(AXES(1),(0:nx1*nx3-1)*dx1,rows*dx2,'Color',[0 0 1],'linewidth',2)
%     plot(AXES(1),[0 nx1*nx3-1]*dx1,([jx2 jx2] -1)*dx2 ,'Color',[1 0 0],'linewidth',2)
    end
    Misfit(jx2) = sum(((round(t(:)/dx2) - timecurve(:))*dt).^2);
end

plot(AXES(2),Trace_T1,x2,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(3),eval_T1(1,:),x2,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(4),eval_T1(2,:),x2,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(4),eval_T1(3,:),x2,'Color',[1 0 0],'linewidth',4);hold on;

plot(AXES(2),Trace_00,x2,'Color',[0 1 0],'linewidth',2)
plot(AXES(5),Misfit,x2,'color',[0 0 1],'linewidth',2);hold on;


% h=legend(AXES(1),'Cartesian Domain','Fourier domain','True','Orientation','horizontal','location','bestoutside');
axis(AXES,'tight')

% set(AXES,'ydir','normal','fontsize',15,'ytick',ytick,'ylim',[1 nx2])
set(AXES,'ydir','normal','fontsize',15,'ylim',[0 nx2-1]*dx2,'box','on')
set(AXES(2:end),'ytick',x2(1:16:nx2),'yticklabel',[],'Xgrid','on','Ygrid','on')
set(AXES(5),'xlim',[0 0.1])

lmid = (nx1/2)*dx1;
a1xtick = (lmid:2*lmid:((nx1*nx3-1)*dx1));
set(AXES(1),'xtick',a1xtick,'xticklabel',1:nx3)
xlabel(AXES(1),'Patch line');ylabel(AXES(1),'Pseudo depth, m')
title(AXES(1),['Image' '; Noise = ' num2str(NSR) '%'])
title(AXES(2),'Stack')
title(AXES(3),'\lambda_1')
title(AXES(4),'\lambda_2, \lambda_3')
title(AXES(5),'Traveltime misfit, ms')

style = hgexport('factorystyle'); 
style.Bounds = 'tight'; 
hgexport(gcf,'-clipboard',style,'applystyle',true);
print -dbitmap  -clipboard