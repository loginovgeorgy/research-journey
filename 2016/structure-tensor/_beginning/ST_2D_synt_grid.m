clear variables
close all;
[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));
%% Sinus Example with attenuation
nx1=512;
nx2=512;
x1 = (-nx1/2:nx1/2-1)/nx1;
x2 = (-nx2/2:nx2/2-1)/nx2;
dx1 = x1(2)-x1(1);
dx2 = x2(2)-x2(1);
[X1,X2]=meshgrid(x1, x2);

angles=20;am=1;f=0*X1;
omega=12;decay=150;

xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
f=f+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
f=f/abs(max(f(:))); f=f+0.0*randn(size(f));

angles=-30;am=1;f1=0*X1;
omega=12;decay=150;

xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
f1=f1+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
f1=f1/abs(max(f1(:))); f1=f1+0.0*randn(size(f1));
f = f + f1;
%% Sinus Example without attenuation
% nx1=256;
% nx2=256;
% x2 = linspace(0,1,nx2); 
% % x1 = 1:nx1;
% x1 = linspace(0,1,nx1); 
% f=zeros(nx2,nx1); % t, x
% for ii=1:nx1
%         f(:,ii)=sin(20*x2+100*x1(ii));
% end
% dx1 = x1(2)-x1(1);
% dx2 = x2(2)-x2(1);

%%%%%% Calculate tensor through Gradient
[dfdx1,dfdx2] = gradient(f,dx1,dx2);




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

tf1 = (fftshift(ifft2(ifftshift(tF.*xi))));
tf2 = (fftshift(ifft2(ifftshift(tF.*zeta))));

T2(:,:,1,1)=tf1.*conj(tf1);
T2(:,:,2,2)=tf2.*conj(tf2);
T2(:,:,2,1)=tf2.*conj(tf1);
T2(:,:,1,2)=tf1.*conj(tf2);
T2 = real(T2);

%%%%%% Calculate directions for all nodes
evec_T1 = nan(2,nx2,nx1);
evec_T2 = nan(2,nx2,nx1);

eval_T1 = nan(nx2,nx1);
eval_T2 = nan(2,nx2,nx1);
for jx1 = 1:nx1
    for jx2 = 1:nx2
        
        %%% "Gradient" tensor
        tmpm = [T1(jx2,jx1,1,1) T1(jx2,jx1,1,2);T1(jx2,jx1,2,1) T1(jx2,jx1,2,2)];
        [~,val,vec] = svd(tmpm);
        [eval_T1(jx2,jx1),ind] = max([val(1,1) val(2,2)]);
        
        if vec(2,ind)<0
            vec(1:2,ind) = -vec(1:2,ind);
        end
        
        evec_T1(:,jx2,jx1) = vec(1:2,ind);
        
        %%% "Fourier" tensor
        tmpm = [T2(jx2,jx1,1,1) T2(jx2,jx1,1,2);T2(jx2,jx1,2,1) T2(jx2,jx1,2,2)];
        [~,val,vec] = svd(tmpm);
        [eval_T2(jx2,jx1),ind] = max([val(1,1) val(2,2)]);
        
        if vec(2,ind)<0
            vec(1:2,ind) = -vec(1:2,ind);
        end
        
        evec_T2(:,jx2,jx1) = vec(1:2,ind);
    end
end
%% Plot Results
x1 = 1:nx1;
x2 = 1:nx2;



%%%%% Plot all directions
% intx1 = 10:10:nx1-10;
% intx2 = 10:10:nx2-10;
% quiver(x1(intx1),x2(intx2),...
%     squeeze(evec_T1(1,intx2,intx1)).*eval_T1(intx2,intx1),...
%     squeeze(evec_T1(2,intx2,intx1)).*eval_T1(intx2,intx1),...
%     'MaxHeadSize',.1,'AutoScaleFactor',1,'Color',[0 0 1])
% 
% quiver(x1(intx1),x2(intx2),...
%     squeeze(evec_T2(1,intx2,intx1)).*eval_T2(intx2,intx1),...
%     squeeze(evec_T2(2,intx2,intx1)).*eval_T2(intx2,intx1),...
%     'MaxHeadSize',.1,'AutoScaleFactor',1,'Color',[1 0 0])
%


%% selection of node to plot
% jx1 = [16:16:210 290:16:500];
% jx2 = [16:16:210 290:16:500];

jx1 = [16:16:496];
jx2 = [16:16:496];

figure(1);
[xxx,yyy] = meshgrid(x1,x2);
% imagesc(x1,x2,f);
f(abs(f)<=0.1) = nan;
surf(xxx,yyy,zeros(size(xxx)),f,'edgecolor','none');hold on;
% surf(xxx,yyy,f,f,'edgecolor','none');hold on;
view(0,90)
cdata = colormap(seismic);

colormap(cdata);
eval_T1 = eval_T1/max(abs(eval_T1(:)));
eval_T2 = eval_T2/max(abs(eval_T2(:)));

%%% "Gradient" tensor results
% A1 = squeeze(evec_T1(1,jx2,jx1));B1 = squeeze(evec_T1(2,jx2,jx1));
% quiver(x1(jx1),x2(jx2),A1,B1,...
%     'MaxHeadSize',.1,'AutoScaleFactor',.1,'Color',[0 0 1])
% 
% % t = x2(jx2) - A1*(x1-x1(jx1))/B1; % equation for a line
% % GradTen = plot(x1(t<=x2(end) & t>x2(1)),t(t<=x2(end) & t>x2(1)),'Color',[0 0 1],'linewidth',2);
% axis  tight equal
% set(gca,'ydir','normal');hold on;



%%% "Fourier" tensor results
A0 = squeeze(evec_T1);B0 = squeeze(evec_T1);
A0(isnan(f)) = nan;B0(isnan(f)) =nan;
G = f;G(~isnan(f))=1;
A2 = squeeze(evec_T1(1,jx2,jx1));B2 = squeeze(evec_T1(2,jx2,jx1));
% A2 = A2.*eval_T1(jx2,jx1);
% B2 = B2.*eval_T1(jx2,jx1);
A2 = A2.*G(jx2,jx1);
B2 = B2.*G(jx2,jx1);
quiver(x1(jx1),x2(jx2),A2,B2,...
    'MaxHeadSize',.5,'AutoScaleFactor',1,'Color',[0 0 0])

% t = x2(jx2) - A2*(x1-x1(jx1))/B2; % equation for a line
% FTen = plot(x1(t<=x2(end) & t>x2(1)),t(t<=x2(end) & t>x2(1)),'Color',[1 0 0],'linewidth',2);
axis tight
set(gca,'ydir','normal');hold on;

% legend([GradTen, FTen],'By Gradient','By Fourier')

set(gcf,'color',[1 1 1]);

axis tight equal;
set(gca,'fontsize',15,'ydir','normal','xlim', [1 nx1],'ylim', [1 nx2])
set(gca,'xtick',[],'ytick',[])
box('off')
% xlabel('Sample')
% ylabel('Sample')


