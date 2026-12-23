clear all; close all;


tmp = load('20141213_014726.0_F7212087.sdata.mat');
data = tmp.SData.Traces(4500:10001,4);
data = data./max(abs(data));
windowSize = 300;
Data = abs(hilbert(data));
tmp0 = Data;
% Data = filter((1/windowSize)*ones(1,windowSize),1,Data);
Data = filter((1/windowSize)*ones(1,windowSize),1,Data);
% set starting values

epsS = 0.02;
epsS = mean(abs(Data));

[p,firstI,lastI] = SignalEnvelope(Data,epsS);
%%
T = (1:length(Data)).';K = 4;
AGCMenv = @(p,t)(p(1)*exp(-p(2)*(1-p(3)*tanh(K*(t-p(4)))).*(t-p(4)).^2));
plot(data,'k');hold on;
% plot(tmp0,'g')
plot(Data,'b')
plot(AGCMenv(p,T),'r')
axis tight;
ylim = get(gca,'ylim');
plot(firstI*[1 1],ylim,'g')
plot(lastI*[1 1],ylim,'y')