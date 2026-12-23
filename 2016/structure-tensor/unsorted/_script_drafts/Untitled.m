
load('event_00007200_2_raw.mat');
trigger.receiverCoordinates = receiverCoordinates';
trigger.eventDetectionTime = eventDetectionTime;
trigger.traces = traces;
trigger.sigma = 5;
trigger.wsize = 50;
trigger.gsr = 2;
trigger.ny = 4;
trigger.nz = 1000;
trigger.nx = 12;
trigger.np = 40;
trigger.dt = .002;
trigger.dz = .002*12500;

[Stack_ST,Stack_MO,UU,VV,WW,Value1,Value2,Value3] = ...
    F_CalculateStacks(trigger);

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