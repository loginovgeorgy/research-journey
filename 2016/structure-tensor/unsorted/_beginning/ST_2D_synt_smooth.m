clear variables
close all;
[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));
%% Sinus Example with attenuation
nx1=256;
nx2=256;

gsr = 1;
sigma = 5;wsize = 40;

x1 = (-nx1/2:nx1/2-1)/nx1;
x2 = (-nx2/2:nx2/2-1)/nx2;
dx1 = x1(2)-x1(1);
dx2 = x2(2)-x2(1);
[X1,X2]=meshgrid(x1, x2);
angles=30;am=1;f=0*X1;
omega=30;decay=150;

xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
f=f+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
f=f/abs(max(f(:))); f=f+0.0*randn(size(f));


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
%%
x1 = 1:nx1;x2 = 1:nx2;jx1 = 1;
subplot(1,6,[1 4])
imagesc(x1,x2,f); colormap(gray);hold on;

for jx2 = 1:nx2
    
    %%% "Gradient" tensor
    tmpm = [T1(jx2,1,1) T1(jx2,1,2);T1(jx2,2,1) T1(jx2,2,2)];
%     [~,val,vec] = svd(tmpm);
    [vec,val] = eig(tmpm);
    [eval_T1(1,jx2),ind] = max([val(1,1) val(2,2)]);
    eval_T1(2,jx2) = min([val(1,1) val(2,2)]);
    
    if vec(2,ind)<0
        vec(1:2,ind) = -vec(1:2,ind);
    end
    
    evec_T1(:,jx2) = vec(1:2,ind);
    
    %%% "Fourier" tensor
    tmpm = [T2(jx2,1,1) T2(jx2,1,2);T2(jx2,2,1) T2(jx2,2,2)];
    % [~,val,vec] = svd(tmpm);
    [vec,val] = eig(tmpm);
    
    [eval_T2(1,jx2),ind] = max([val(1,1) val(2,2)]);
    eval_T2(2,jx2) = min([val(1,1) val(2,2)]);
    
    if vec(2,ind)<0
        vec(1:2,ind) = -vec(1:2,ind);
    end
    
    evec_T2(:,jx2) = vec(1:2,ind);
    
    
    if mod(jx2,24)==0
        A1 = evec_T1(1,jx2);B1 = evec_T1(2,jx2);
        quiver(x1(jx1),x2(jx2),A1,B1,...
            'MaxHeadSize',.1,'AutoScaleFactor',.1,'Color',[0 0 1])
        t = x2(jx2) - A1*(x1-x1(jx1))/B1; % equation for a line
%         t = round(t/dx2);
        plot(x1(t<=x2(end) & t>x2(1)),t(t<=x2(end) & t>x2(1)),'Color',[0 0 1],'linewidth',2);
        hold on;
        
        A2 = evec_T2(1,jx2);B2 = evec_T2(2,jx2);
        quiver(x1(jx1),x2(jx2),A2,B2,...
            'MaxHeadSize',.1,'AutoScaleFactor',.1,'Color',[1 0 0])
        
        t = x2(jx2) - A2*(x1-x1(jx1))/B2; % equation for a line
        plot(x1(t<=x2(end) & t>x2(1)),t(t<=x2(end) & t>x2(1)),'Color',[1 0 0],'linewidth',2);
    end
end
%% Plot Results
axis  tight equal
set(gca,'ydir','normal');

set(gcf,'color',[1 1 1]);
xlabel('Sample')
ylabel('Sample')
pos = get(gca,'position');
set(gca,'fontsize',15,'ydir','normal','position',[0 pos(2:end)])

subplot(1,5,4);
% plot(eval_T1(1,:),1:nx2,'Color',[0 0 1],'linewidth',1.5);hold on;
% plot(eval_T2(1,:),1:nx2,'Color',[1 0 0],'linewidth',1.5)

plot(eval_T1(1,:),...
    1:nx2,'Color',[0 0 1],'linewidth',1.5);hold on;
plot(eval_T2(1,:),...
    1:nx2,'Color',[1 0 0],'linewidth',1.5)

xlabel('Max eig value')
ylabel('Sample')
set(gca,'fontsize',15,'ydir','normal')
axis tight;

subplot(1,5,5);
plot(eval_T1(2,:),1:nx2,'Color',[0 0 1],'linewidth',1.5);hold on;
plot(eval_T2(2,:),1:nx2,'Color',[1 0 0],'linewidth',1.5)
xlabel('Min eig value')
ylabel('Sample')
set(gca,'fontsize',15,'ydir','normal')
axis tight;


