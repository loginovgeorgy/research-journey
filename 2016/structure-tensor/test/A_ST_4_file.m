clear variables;close all;


sigma = 200;
nx = 12;
ny = 4;
np = 49;
dt = .002;
filename ='SEG_synth';
% filename = '00002436';
load([filename '.mat'])
triggerST.receiverCoordinates = receiverCoordinates;
nt = size(traces,1);
% traces = F_filtering(traces);
triggerST.eventDetectionTime = eventDetectionTime;
triggerST.traces = traces;
triggerST.sigma = sigma;
triggerST.nx = nx;
triggerST.ny = ny;
triggerST.nt = nt;
triggerST.np = np;
triggerST.dt = dt;


%% F_CalculateStacks
[triggerST,SPlaneB]= F_CalculateStacks(triggerST);


%% Plot Results
Stack_MO = triggerST.Stack_MO;
Stack_ST = triggerST.Stack_ST;
veluv = .3048./sqrt(triggerST.Px.^2 + triggerST.Py.^2);
lambda1 = triggerST.Lambda1;
lambda2 = triggerST.Lambda2;
lambda3 = triggerST.Lambda3;

f = triggerST.traces;
f = F_MoveTraces(f,round((eventDetectionTime-min(eventDetectionTime(:)))/.002));
Stack_MO = F_MoveTraces(Stack_MO,round((triggerST.iTau0-min(triggerST.iTau0(:)))/.002));
Stack_ST = F_MoveTraces(Stack_ST,round((triggerST.iTau0-min(triggerST.iTau0(:)))/.002));
veluv = F_MoveTraces(veluv,round((triggerST.iTau0-min(triggerST.iTau0(:)))/.002));
lambda1 = F_MoveTraces(lambda1,round((triggerST.iTau0-min(triggerST.iTau0(:)))/.002));
lambda2 = F_MoveTraces(lambda2,round((triggerST.iTau0-min(triggerST.iTau0(:)))/.002));
lambda3 = F_MoveTraces(lambda3,round((triggerST.iTau0-min(triggerST.iTau0(:)))/.002));


% Stack_MO = Stack_MO(300:500,:);
% Stack_ST = Stack_ST(300:500,:);
% f = f(300:500,:);
% lambda1 = lambda1(300:500,:);
% lambda2 = lambda2(300:500,:);
% lambda3 = lambda3(300:500,:);
% veluv = veluv(300:500,:);

nt = size(f,1);
screensize = get(0,'screensize');
screensize = [screensize(3) screensize(4) screensize(3) screensize(4)];
figure('color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);


AXES(1) = axes('Units','CENTIMETERS','position',[1.4 1.25 12 17],'nextplot','add');
AXES(2) = axes('Units','CENTIMETERS','position',[14.76 1.25 12 17],'nextplot','add');

f = f./repmat(max(abs(f)),size(f,1),1)/2;
StackMOp = Stack_MO./repmat(max(abs(Stack_MO)),size(Stack_MO,1),1)/2;
StackMOp = StackMOp + repmat(1:size(StackMOp,2),size(StackMOp,1),1);

StackSTp = Stack_ST./repmat(max(abs(Stack_MO)),size(Stack_ST,1),1)/2;
StackSTp = StackSTp + repmat(1:size(StackSTp,2),size(StackSTp,1),1);

% Plot Image
imagesc(1:nt,1:nx*ny*np,single(f'),'Parent',AXES(1));colormap(gray);
ytick = (nx*ny/2):(nx*ny):(nx*ny*np);
set(AXES(1),'ydir','normal','ytick',ytick,'yticklabel',1:np)
title(AXES(1),['Image ' filename])
ylabel(AXES(1),'Patch')
xlabel(AXES(1),'Sample')

% Plot Stacks
plot(AXES(2),single(StackSTp(1:end,:)),'color',[0 0 1],'linewidth',1);
plot(AXES(2),single(StackMOp(1:end,:)),'color',[0 .8 0],'linewidth',1);
% plot(nan,nan,'color',[0 0 1],'linewidth',1);
% plot(nan,nan,'color',[0 1 0],'linewidth',1);

set(AXES(2),'ydir','normal','ytick',1:np,'yticklabel',1:np)
axis(AXES,'tight');
title(AXES(2),'Partial Stack')
ylabel(AXES(2),'Patch')
xlabel(AXES(2),'Sample')

set(AXES,'fontsize',12)

        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dbitmap',[filename '_data' '.jpg'])
%%
jp = 6;
f1 = f(:,(jp-1)*nx*ny + 1:(jp)*nx*ny);

Stack_ST1 = Stack_ST(:,jp);
Stack_MO1 = Stack_MO(:,jp);
lambda11 = lambda1(:,jp);
lambda21 = lambda2(:,jp);
lambda31 = lambda3(:,jp);
veluv1 = veluv(:,jp);


figure('color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
AXES(1) = axes('Units','CENTIMETERS','position',[1.4  1.25 12 17],'nextplot','add','box','on');
AXES(2) = axes('Units','CENTIMETERS','position',[14.76  1.25 12 17],'nextplot','add','box','on');

imagesc(1:nt,1:nx*ny,single(f1'),'Parent',AXES(1));colormap(gray);
ytick = (nx*ny/2);
set(AXES(1),'ydir','normal','ytick',ytick,'yticklabel',jp)
title(AXES(1),['Image ' filename])
ylabel(AXES(1),'Patch')
xlabel(AXES(1),'Sample')

% Plot Stacks
plot(AXES(2),single(Stack_ST1(1:end,:)),'color',[0 0 1],'linewidth',1);
plot(AXES(2),single(Stack_MO1(1:end,:)),'color',[0 .8 0],'linewidth',1);
% plot(nan,nan,'color',[0 0 1],'linewidth',1);
% plot(nan,nan,'color',[0 1 0],'linewidth',1);

set(AXES(2),'ydir','normal','ytick',0,'yticklabel',jp)
axis(AXES,'tight');
title(AXES(2),'Partial Stack')
ylabel(AXES(2),'Patch')
xlabel(AXES(2),'Sample')

set(AXES,'fontsize',12)

style = hgexport('factorystyle');
style.Bounds = 'tight';
hgexport(gcf,'-clipboard',style,'applystyle',true);
print('-dbitmap',[filename '_patch' '.jpg'])