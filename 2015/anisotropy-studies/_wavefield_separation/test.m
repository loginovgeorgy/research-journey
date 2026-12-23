clear variables;close all;
% tmp = load('20120610153058360.sdata.mat');
% tmp = load('20150914164205_F9530163_1_8845_msec.sdata.mat');
tmp = load('Exp_20150914164205_F9530163_1.8845_msec.sdata.mat');
time = tmp.SData.Time/1000;
% tmp = load('TestData_1.sdata.mat');
nt = 1;
cdata = tmp.SData.Traces(:,(nt - 1)*3 + 1:nt*3);
tmp = cdata;
% tmp = load('traceData.mat');
% cdata = tmp.Data;
% tmp = load('traceData.mat');
% cdata = tmp.Data(:,:);
cdata = cdata/max(abs(cdata(:)));
cdata = C_3CSDataWFSeparation(cdata);
figure;

subplot(211)
plot(time,cdata(:,1) + 1.5,'color',[.8 0 0]); hold on;
plot(time,cdata(:,2),'color',[0 .8 0] );
plot(time,cdata(:,3) - 1.5,'color',[0 0 .8]);
plot([1.598 1.598],[-2 2],'k');
axis tight;
set(gca,'ytick',[-1.5 0 1.5],'yticklabel',{'X','Y','Z'})

maxIter = 5;
[approx(:,1),para1] = sepAGCM_2(cdata(:,1),maxIter);
[approx(:,2),para2] = sepAGCM_2(cdata(:,2),maxIter);
[approx(:,3),para3] = sepAGCM_2(cdata(:,3),maxIter);

subplot(212)
% approx = approx/max(abs(approx(:)));
% plot(approx(:,1) + 1.5,'color',[.8 0 0]); hold on;
% plot(approx(:,2),'color',[0 .8 0] );
% plot(approx(:,3) - 1.5,'color',[0 0 .8]);

data = abs(hilbert(cdata));
data = data/max(abs(data(:)));
plot(time,data(:,1) + 1.5,'color',[.5 0 0]); hold on;
plot(time,data(:,2),'color',[0 .5 0] );
plot(time,data(:,3) - 1.5,'color',[0 0 .5]);
axis tight;

set(gca,'ytick',[-1.5 0 1.5],'yticklabel',{'X','Y','Z'})
AGCMenv = @(p,t)(p(1)*exp(-p(2)*(1-p(3)*tanh(4*(t-p(4)))).*(t-p(4)).^2));
chirp = zeros(size(data));
for k=1:1
    chirp(:,1) = chirp(:,1) + (AGCMenv(para1(:,k),1:size(data,1))');
    chirp(:,2) = chirp(:,2) + AGCMenv(para2(:,k),1:size(data,1))';
    chirp(:,3) = chirp(:,3) + AGCMenv(para3(:,k),1:size(data,1))';
end
set(gcf,'color',[1 1 1])
% subplot(313)
% chirp = chirp/max(abs(chirp(:)));
% plot(chirp(:,1) + 1,'color',[.8 0 0]); hold on;
% plot(chirp(:,2),'color',[0 .8 0] );
% plot(chirp(:,3) - 1,'color',[0 0 .8]);
% axis tight;