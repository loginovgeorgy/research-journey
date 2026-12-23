clear variables;close all
sigma = 20;
nx = 12;
ny = 4;
nt = 2000;
np = 40;
dt = .002;

load('00002836.mat');
receiverCoordinates = triggerST.receiverCoordinates;
eventDetectionTime = triggerST.eventDetectionTime;

Stack_ST = zeros(nt,np);
Stack_MO = zeros(nt,np);
Lambda1 = zeros(nt,np);
Lambda2 = zeros(nt,np);
Lambda3 = zeros(nt,np);
dX = zeros(nt,np);
dY = zeros(nt,np);
dT = zeros(nt,np);
Px = zeros(nt,np);
Py = zeros(nt,np);

for jp = 1:np
   
    traces = triggerST.traces(1:nt,(jp-1)*nx*ny + 1:(jp)*nx*ny);
    xRecUV = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
    
    [Stack,~,lam1,lam2,lam3,sdx,sdy,sdt] = F_Stensor4Patch(traces,nx,ny,nt,dt,xRecUV,sigma);
    
    %%% Stack by moveout correction
    tmp_timecurve = eventDetectionTime((jp-1)*nx*ny + 1:(jp)*nx*ny);
    [~,~,~,~,~,~,xRecXY] = F_uv2xy(xRecUV,nx,ny);
    iTau0 = F_GetInterpTau0(xRecXY,tmp_timecurve,nx,ny);
    timecurve = round((tmp_timecurve - iTau0)/dt);
    Stack2 = zeros(nt,1);
    for k = 1:nx*ny
        tmp = reshape(traces(:,k),[],1);
        tmp = circshift(tmp,-timecurve(k));
        Stack2 = tmp + Stack2;
    end
    Stack2(1:abs(min(timecurve))) = 0;
    Stack2(end - abs(max(timecurve))+1:end) = 0;
    %%% 
    
    %%% Fill output
    Stack_MO(:,jp) = reshape(Stack2,[],1);
    Stack_ST(:,jp) = reshape(Stack,[],1);
    Lambda1(:,jp) = reshape(lam1,[],1);
    Lambda2(:,jp) = reshape(lam2,[],1);
    Lambda3(:,jp) = reshape(lam3,[],1);
    dX(:,jp) = reshape(sdx,[],1);
    dY(:,jp) = reshape(sdy,[],1);
    dT(:,jp) = reshape(sdt,[],1);
    Px(:,jp) = reshape((-sdx./sdt),[],1);
    Py(:,jp) = reshape((-sdy./sdt),[],1);
end

%% Plot Results
screensize = get(0,'screensize');
screensize = [screensize(3) screensize(4) screensize(3) screensize(4)];
figure('color',[1 1 1],'position',[.0047 .0611 .9932 .8435].*screensize);

AXES(1) = axes('Units','Pixels','position',[.04 .0741 .45 .73].*screensize,'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[.53 .0741 .45 .73].*screensize,'nextplot','add');

f = triggerST.traces;
f = f./repmat(max(abs(f)),size(f,1),1);

StackMOp = Stack_MO./repmat(max(abs(Stack_MO)),size(Stack_MO,1),1)/2;
StackMOp = StackMOp + repmat(1:size(StackMOp,2),size(StackMOp,1),1);

StackSTp = Stack_ST./repmat(max(abs(Stack_MO)),size(Stack_ST,1),1)/2;
StackSTp = StackSTp + repmat(1:size(StackSTp,2),size(StackSTp,1),1);

% Plot Image
imagesc(1:nt,1:nx*ny*np,f','Parent',AXES(1));colormap(gray);
ytick = (nx*ny/2):(nx*ny):(nx*ny*np);
set(AXES(1),'ydir','normal','ytick',ytick,'yticklabel',1:np)
title(AXES(1),'Image')
ylabel(AXES(1),'Patch')
xlabel(AXES(1),'Sample')

% Plot Stacks
plot(AXES(2),StackSTp(1:end,:),'color',[0 0 1],'linewidth',1);
plot(AXES(2),StackMOp(1:end,:),'color',[0 .8 0],'linewidth',.1);
set(AXES(2),'ydir','normal','ytick',1:np,'yticklabel',1:np)
axis(AXES,'tight');
title(AXES(2),'Stack: Blue - by Structure tensor; Green - by moveout')
ylabel(AXES(2),'Patch')
xlabel(AXES(2),'Sample')

set(AXES,'fontsize',15)