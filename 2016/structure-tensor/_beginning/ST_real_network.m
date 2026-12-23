clear variables
close all;

[thisFolderName, thisFileName, ~] = fileparts(mfilename('fullpath'));    
localMatlabFolder = 'st_sub_fnc';  addpath(genpath(localMatlabFolder));
%%%%%%

sigma = 5;wsize = 50;gsr = 2;NSR = 0;
ny = 4;
nz = 1500;
nx = 12;
np = 40;
patches = 1:np;

[xxn,yyn]=ndgrid(1:nx,1:ny);
nXnY = [reshape(xxn,[],1) reshape(yyn,[],1)];
%%
% load('event_00007200_2_raw.mat');
% load('20140209T013400_00002349_1.mat');
% receiverCoordinates(3,:) = 0;
% receiverCoordinates = receiverCoordinates';

load('00002349.mat');

dt = .002;
dz = .002*12500;


%%
Stack_ST = zeros(nz,length(patches));
Stack_MO = zeros(nz,length(patches));
UU = zeros(nz,length(patches));
VV = zeros(nz,length(patches));
WW = zeros(nz,length(patches));
Value1 = zeros(nz,length(patches));
Value2 = zeros(nz,length(patches));
Value3 = zeros(nz,length(patches));
Time = zeros(1,length(patches));

ip = 1;
for jp = patches
    
    timecurve = eventDetectionTime((jp-1)*nx*ny + 1:(jp)*nx*ny);
    xRecIn = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
    
    [XY,...
        dx,dy,...
        du,dw,...
        dudx,dudy,...
        dwdx,dwdy] = F_RotateSurvay(xRecIn(:,1:2),nx,ny);
    
    iTau0 = F_GetInterpTau0(XY,timecurve,nx,ny);
    timecurve = round((timecurve - iTau0)/dt);
    
    f = traces(1:nz,(jp-1)*nx*ny + 1:(jp)*nx*ny);
    f = reshape(f,nz,nx,ny);
    
    %%%%%% Calculate tensor through Gradient
    [dfdu,tdfdz,dfdw] = gradient(f,du,dz,dw);
    tdfdx = dfdu*dudx + dfdw*dwdx;
    tdfdy = dfdu*dudy + dfdw*dwdy;
    %     [tdfdx,tdfdz,tdfdy] = gradient(f,dx,dz,dy);
    
    dfdx = zeros(nz,nx);dfdz = zeros(nz,nx);dfdy = zeros(nz,nx);
    for k = 1:ny
        dfdx = dfdx + F_GaussSmoothing2D(tdfdx(:,:,k),gsr) /ny;
        dfdz = dfdz + F_GaussSmoothing2D(tdfdz(:,:,k),gsr) /ny;
        dfdy = dfdy + F_GaussSmoothing2D(tdfdy(:,:,k),gsr) /ny;
    end
    
    T(:,1)=mean(dfdx.*dfdx,2);
    T(:,2)=mean(dfdx.*dfdz,2);
    T(:,3)=mean(dfdx.*dfdy,2);
    T(:,4)=mean(dfdz.*dfdz,2);
    T(:,5)=mean(dfdz.*dfdy,2);
    T(:,6)=mean(dfdy.*dfdy,2);
    
    T = F_GaussSmoothing1D(T,sigma,wsize);
    %%%%%% Calculate directions for all nodes
    Trace_T1 = zeros(nz,1);
    Trace_00 = zeros(nz,1);
    f = reshape(f,[],1);
    
    for jz = 1:nz
        %%% "Gradient" tensor
        tmpm = [
            T(jz,1) T(jz,2) T(jz,3);...
            T(jz,2) T(jz,4) T(jz,5);...
            T(jz,3) T(jz,5) T(jz,6)];
        [vec,val] = eig(tmpm);
        [~,ind] = max([val(1,1) val(2,2) val(3,3)]);
        
        valu = sort([val(1,1); val(2,2); val(3,3)],'descend');
        
        if vec(2,ind)<0
            vec(1:3,ind) = -vec(1:3,ind);
        end
        
        t = -vec(1,ind)*(xRecIn(:,1)-mean(xRecIn(:,1)))/vec(2,ind) - ...
            vec(3,ind)*(xRecIn(:,2)-mean(xRecIn(:,2)))/vec(2,ind);
        
        t = round(t/dz);
        rows = t + jz;
        ind1 = find(rows>0 & rows<nz);
        rows = rows(ind1);
        cols = nXnY(ind1,1);
        slic = nXnY(ind1,2);
        
        indexes = (slic-1)*nx*nz + (cols-1)*nz + rows;
        
        Trace_T1(jz) = sum(f(indexes));
        
        indexes1 = reshape(timecurve,1,[]) + (0:nx*ny-1)*nz +jz;
        if max(timecurve + jz)<=nz && min(timecurve + jz)>=1
            Trace_00(jz) = sum(f(indexes1));
        end
        
        UU(jz,ip) = vec(1,ind);
        VV(jz,ip) = vec(2,ind);
        WW(jz,ip) = vec(3,ind);
        
        Value1(jz,ip) = valu(1);
        Value2(jz,ip) = valu(2);
        Value3(jz,ip) = valu(3);
    end
    
    Stack_MO(:,ip) = Trace_00;
    Stack_ST(:,ip) = Trace_T1;
    Time(ip) = min(timecurve);
    ip = ip + 1;
end

%%

Stack1p = Stack_MO./repmat(max(abs(Stack_MO)),size(Stack_MO,1),1);
Stack1p = Stack1p + repmat(1:size(Stack1p,2),size(Stack1p,1),1);
%
Stack2p = Stack_ST./repmat(max(abs(Stack_ST)),size(Stack_ST,1),1);
Stack2p = Stack2p + repmat(1:size(Stack2p,2),size(Stack2p,1),1);

plot(Stack1p(1:end,:),'k');axis tight;hold on;
plot(Stack2p(1:end,:),'r');axis tight;

set(gca,'ydir','normal');
set(gcf,'color',[1 1 1]);
% xlabel('Sample')
set(gca,'fontsize',15,'ydir','normal')
xlabel('Sample')
ylabel('Patch')