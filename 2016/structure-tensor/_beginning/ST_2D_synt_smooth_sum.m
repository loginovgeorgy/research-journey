clear variables
close all;
[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));
% nx1=256;
% nx2=1024;
% x1 = linspace(0,2000,nx1);
% dx1 = x1(2)-x1(1);
% [x2,f,timecurve] = Gen_SData(nx2,x1,zeros(size(x1)),zeros(size(x1)),[0 0 0]);
% 
% dx2 = x2(2)-x2(1);
% f=f/max(abs(f(:))); f=f+.5*randn(size(f));
% gsr = 5;
% strace = F_STraceCalc(f,timecurve);
%%%%%%
nx1=256;
nx2=256;
gsr = 2;
sigma = 5;
wsize = 40;

x1 = (-nx1/2:nx1/2-1)/nx1;
x2 = (-nx2/2:nx2/2-1)/nx2;
dx1 = x1(2)-x1(1);
dx2 = x2(2)-x2(1);
[X1,X2]=meshgrid(x1, x2);

angles=15;am=1;
omega=30;decay=150;
NSR = 0;
xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);

f = am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
f=f/abs(max(f(:))); f=f+randn(size(f))*(NSR/100);
K0 = -tan(angles*pi/180);
%%%%%% Calculate tensor through Gradient
[dfdx1,dfdx2] = gradient(f,dx1,dx2);

dfdx1 = F_GaussSmoothing2D(dfdx1,gsr);
dfdx2 = F_GaussSmoothing2D(dfdx2,gsr);
T1(:,:,1,1) = (dfdx1.*dfdx1);
T1(:,:,2,2) = (dfdx2.*dfdx2);
T1(:,:,1,2) = (dfdx1.*dfdx2);
T1(:,:,2,1) = (dfdx2.*dfdx1);

%%%%%% Calculate tensor through Fourier
[xi,zeta]=meshgrid(...
    linspace(-1/(2*dx1),1/(2*dx1),nx1),... Set grid in f-k domain (Nyquist = 1/2/dxi)
    linspace(-1/(2*dx2),1/(2*dx2),nx2));
CONSTANT = 2*pi;

tF = CONSTANT*1i*fftshift(fft2(ifftshift(f)));
tF(:,1)=0;tF(1,:)=0;
tF(:,end)=0;tF(end,:)=0;
tf1 = (fftshift(ifft2(ifftshift(tF.*xi))));
tf2 = (fftshift(ifft2(ifftshift(tF.*zeta))));

tf1 = F_GaussSmoothing2D(tf1,gsr);
tf2 = F_GaussSmoothing2D(tf2,gsr);

T2(:,:,1,1) = (tf1.*conj(tf1));
T2(:,:,2,2) = (tf2.*conj(tf2));
T2(:,:,1,2) = (tf1.*conj(tf2));
T2(:,:,2,1) = (tf2.*conj(tf1));
T2 = real(T2);

T1 = squeeze(mean(T1,2));
T2 = squeeze(mean(T2,2));

T2 = F_GaussSmoothing1D(T2,sigma,wsize);
T1 = F_GaussSmoothing1D(T1,sigma,wsize);

%%%%%% Calculate directions for all nodes
evec_T1 = nan(2,nx2);
evec_T2 = nan(2,nx2);
eval_T1 = nan(2,nx2);
eval_T2 = nan(2,nx2);

Trace_T1 = zeros(nx2,1);
Trace_T2 = zeros(nx2,1);
Trace_00 = zeros(nx2,1);
K1 = zeros(nx2,1);
K2 = zeros(nx2,1);

Data = reshape(f,[],1);
%%
% 1          31        1920         973

figure('color',[1 1 1],'position',[9          66        1907         911]);
AXES(1) = axes('Units','Pixels','position',[80 80 800 800],'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[900 80 240 800],'nextplot','add');
AXES(3) = axes('Units','Pixels','position',[1150 80 240 800],'nextplot','add');
AXES(4) = axes('Units','Pixels','position',[1400 80 240 800],'nextplot','add');
AXES(5) = axes('Units','Pixels','position',[1650 80 240 800],'nextplot','add');
%%
imagesc(1:nx1,1:nx2,f,'Parent',AXES(1)); colormap(gray);hold on;
ytick = get(AXES(1),'ytick');
Plotfrec = 16;
for jx2 = 1:nx2
    
    %%%%%%%%% "Gradient" tensor
    tmpm = [T1(jx2,1,1) T1(jx2,1,2);T1(jx2,2,1) T1(jx2,2,2)];
    [V,val] = eig(tmpm);
    [~,ind] = max([val(1,1) val(2,2)]);
    eval_T1(:,jx2) =  sort([val(1,1); val(2,2);],'descend');
    
    if V(2,ind)<0
        V(1:2,ind) = -V(1:2,ind);
    end
    
    evec_T1(:,jx2) = V(1:2,ind);
    K1(jx2) = (-V(1,ind)/V(2,ind));
    
    t = x1*K1(jx2);
    
    cols = 1:nx1;
    rows = round(t/dx2)+jx2;
    ind1 = find(rows>0 & rows<nx2+1);
    rows = rows(ind1);
    cols = cols(ind1);
    
    indexes = (cols-1)*nx2+rows;
    Trace_T1(jx2) = sum(Data(indexes));
    
    if mod(jx2,Plotfrec)==0
        plot(AXES(1),cols,rows,'Color',[0 0 1],'linewidth',2)
    end

    %%%%%%%%% "Fourier" tensor
    tmpm = [T2(jx2,1,1) T2(jx2,1,2);T2(jx2,2,1) T2(jx2,2,2)];
    % [~,val,vec] = svd(tmpm);
    [V,val] = eig(tmpm);
    [~,ind] = max([val(1,1) val(2,2)]);
    eval_T2(:,jx2) =  sort([val(1,1); val(2,2);],'descend');
    
    if V(2,ind)<0
        V(1:2,ind) = -V(1:2,ind);
    end
    evec_T2(:,jx2) = V(1:2,ind);
    K2(jx2) = (-V(1,ind)/V(2,ind));
    
    t = x1*K2(jx2);
   
    cols = 1:nx1;
    rows = round(t/dx2)+jx2;
    ind1 = find(rows>0 & rows<nx2+1);
    rows = rows(ind1);
    cols = cols(ind1);
    
    indexes = (cols-1)*nx2+rows;
    Trace_T2(jx2) = sum(Data(indexes));
    
    if mod(jx2,Plotfrec)==0
        plot(AXES(1),cols,rows,'Color',[1 0 0],'linewidth',2)
    end
    
    %%%%%%%%% Summation with K0
    t = x1*K0;
    cols = 1:nx1;
    rows = round(t/dx2)+jx2;
    ind1 = find(rows>0 & rows<nx2+1);
    rows = rows(ind1);
    cols = cols(ind1);
    
    indexes = (cols-1)*nx2+rows;
    Trace_00(jx2) = sum(Data(indexes));
   
    if mod(jx2,Plotfrec)==0
        plot(AXES(1),cols,rows,'Color',[0 1 0],'linewidth',2)
    end
end

plot(AXES(2),Trace_T1,1:nx2,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(3),eval_T1(1,:),1:nx2,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(4),eval_T1(2,:),1:nx2,'Color',[0 0 1],'linewidth',4);hold on;
plot(AXES(5),atan(-K1)*180/pi,1:nx2,'color',[0 0 1],'linewidth',4);hold on;

plot(AXES(2),Trace_T2,1:nx2,'Color',[1 0 0],'linewidth',2);hold on;
plot(AXES(3),eval_T2(1,:),1:nx2,'Color',[1 0 0],'linewidth',2)
plot(AXES(4),eval_T2(2,:),1:nx2,'Color',[1 0 0],'linewidth',2)
plot(AXES(5),atan(-K2)*180/pi,1:nx2,'color',[1 0 0],'linewidth',2);hold on;

plot(AXES(2),Trace_00,1:nx2,'Color',[0 1 0],'linewidth',.1)
plot(AXES(5),[angles angles],[1 nx2],'color',[0 .8 0],'linewidth',2);hold on;


% h=legend(AXES(1),'Cartesian Domain','Fourier domain','True','Orientation','horizontal','location','bestoutside');
axis(AXES,'tight')

% set(AXES,'ydir','normal','fontsize',15,'ytick',ytick,'ylim',[1 nx2])
set(AXES,'ydir','normal','fontsize',15,'ylim',[1 nx2],'box','on')
set(AXES(2:end),'ytick',1:16:nx2,'yticklabel',[],'Xgrid','on','Ygrid','on')
set(AXES(5),'xlim',angles+angles*[-1 1]/2,'xtick',angles+angles*[-1 0 1]/2)

xlabel(AXES(1),'Sample');ylabel(AXES(1),'Sample')
xlabel(AXES(1),'Sample');ylabel(AXES(1),'Sample')
title(AXES(1),['Image: \omega = ' num2str(omega) '; Noise = ' num2str(NSR) '%'])
title(AXES(2),'Stack')
title(AXES(3),'\lambda_1')
title(AXES(4),'\lambda_2')
title(AXES(5),'Incline angle')



% % style = hgexport('factorystyle'); 
% % style.Bounds = 'tight'; 
% % hgexport(gcf,'-clipboard',style,'applystyle',true);
% % print -dbitmap  -clipboard