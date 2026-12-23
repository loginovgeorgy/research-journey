clear variables;close all;
files = {'6525';'7902';'2517';'7200'; '2436';'2836'; '2514'; '821';};
files2 = {'00006525';'00007902';'00002517';'00007200'; '00002436';'00002836'; '00002514'; '00000821';};
% files={'2436'};
% files2={'00002436'};
% files ={'SynthEAGE'};
% files2 ={'SynthEAGE'};
files ={'SEG_synth'};
files2 ={'SEG_synth'};
printing = 0;
path = 'Figures';
for k = 1
filename = files{k};
close all
sigma = 20;
nx = 12;
ny = 4;
np = 40;
% np = 49;
dt = .002;

load([files2{k} '.mat']);
triggerST.receiverCoordinates = receiverCoordinates;
nt = size(traces,1);
% % traces = F_filtering(traces,dt);
triggerST.eventDetectionTime = eventDetectionTime;
triggerST.eventCoordinates = eventCoordinates;
triggerST.traces = traces;
triggerST.sigma = sigma;
triggerST.nx = nx;
triggerST.ny = ny;
triggerST.nt = nt;
triggerST.np = np;
triggerST.dt = dt;


%% F_CalculateStacks
triggerST = F_CalculateStacks(triggerST);


%% Plot Results
Stack_MO = triggerST.Stack_MO;
Stack_ST = triggerST.Stack_ST;

screensize = get(0,'screensize');
screensize = [screensize(3) screensize(4) screensize(3) screensize(4)];
figure('color',[1 1 1],'position',[.0047 .0611 .9932 .8435].*screensize);

AXES(1) = axes('Units','Pixels','position',[.04 .0741 .45 .73].*screensize,'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[.53 .0741 .45 .73].*screensize,'nextplot','add');

f = triggerST.traces;
f = f./repmat(max(abs(f)),size(f,1),1);

StackMOp = Stack_MO./repmat(max(abs(Stack_ST)),size(Stack_MO,1),1)/2;
StackMOp = StackMOp + repmat(1:size(StackMOp,2),size(StackMOp,1),1);

StackSTp = Stack_ST./repmat(max(abs(Stack_ST)),size(Stack_ST,1),1)/2;
StackSTp = StackSTp + repmat(1:size(StackSTp,2),size(StackSTp,1),1);

% Plot Image
imagesc(1:nt,1:nx*ny*np,single(f'),'Parent',AXES(1));colormap(gray);
ytick = (nx*ny/2):(nx*ny):(nx*ny*np);
set(AXES(1),'ydir','normal','ytick',ytick,'yticklabel',1:np)
title(AXES(1),'Image')
ylabel(AXES(1),'Patch')
xlabel(AXES(1),'Sample')

% Plot Stacks
plot(AXES(2),single(StackSTp(1:end,:)),'color',[0 0 1],'linewidth',1);
plot(AXES(2),single(StackMOp(1:end,:)),'color',[0 .8 0],'linewidth',.1);
set(AXES(2),'ydir','normal','ytick',1:np,'yticklabel',1:np)
axis(AXES,'tight');
title(AXES(2),'Stack: Blue - by Structure tensor; Green - by moveout')
ylabel(AXES(2),'Patch')
xlabel(AXES(2),'Sample')

set(AXES,'fontsize',15)

save(['Stacks_' filename],'Stack_MO','Stack_ST','triggerST')
if printing == 1
    style = hgexport('factorystyle');
    style.Bounds = 'tight';
    hgexport(gcf,'-clipboard',style,'applystyle',true);
    print('-dbitmap',fullfile(path,[filename '_0_SData' '.jpg']))
end
end