clear variables;
close all;
% t=linspace(-100,100,512);dt=t(2)-t(1);
% ps=[1,0.016,0.8,0,0.82566,0.06,0.3];

% t=linspace(0,10,512);dt=t(2)-t(1);
% ps=[1,10, .6, 5, 10, 5, 0];
t=linspace(0,1,512);dt=t(2)-t(1);
% ps = [1,500,1,.5,150,1000,0];
ps = [1,500,1,.5,150,1000,0];

SNR=.05;
filename = ([num2str(ps(2)) '_' num2str(ps(3)) '_' num2str(ps(4))...
    '_' num2str(ps(5)) '_' num2str(ps(6)) ...
    '_time_' num2str(min(t)) '_' num2str(max(t)) '_dt_' num2str(dt) '_SNR_' num2str(SNR)]);

Data = F_Signal(t,ps);
Data = Data + randn(size(Data))*SNR;
%%
[p,~,p0] = M_getTheP(Data,t);
[~, tau0]=max(abs(hilbert(Data)));
tau0=t(tau0);
p01=[1, rand, rand, tau0];
[p2,~] = fminsearch(@(p2) C_Lval(p2,abs(hilbert(Data)),t),p01,optimset('Display','iter'));
maxIter=100;
maxRes=0.2;
minResChange=eps;
[APP,OUT,RES,para] = sepAGCM_test(Data,maxRes,minResChange,maxIter,eps);
para=fliplr(para);
maxIter=size(para,2);

para=fliplr(para);
para(4,end)=t(para(4,end));
disp([{'p_st'} {'p_0'} {'p_lsq'} {'p_fmin'} {'p_fmin2'}]);

for k=1:4
    disp([ps(k) p0(k) para(k,end) p(k) p2(k)])
end

%%
close all;
figure('color',[1 1 1],'Position',[688 33 675 665]);
plot(t,abs(hilbert(Data)),'--k','linewidth',2);hold on;
plot(t,F_Envelope(t,p),'r');
plot(t,F_Envelope(t,p2),'.-g');
plot(t,APP(:,end),'--b');
legend('Data','Nelder-Mid, initial from AGCM','Nelder-Mid, random initial','sepAGCM','location','best')
set(gca,'fontsize',15);
xlabel('Time')
axis tight;
f = getframe(gcf);
imwrite(f.cdata,fullfile('Output_Compare',['CompareEnvelopes_' filename  '_.png']))
%%
close all
figure('color',[1 1 1],'Position',[688 33 675 665]);
plot(t, Data,'k');hold on;
H1=plot([ps(4) ps(4)],[min(Data) max(Data)],'--k','linewidth',2);
H2=plot(([p(4) p(4)]),[min(Data) max(Data)],'r','linewidth',2);
H3=plot(([p2(4) p2(4)]),[min(Data) max(Data)],'.-g','linewidth',2);
H4=plot(([para(4,end) para(4,end)]),[min(Data) max(Data)],'--b','linewidth',2);
LL=legend([H1,H2,H3,H4],'Original','Nelder-Mid, initial from AGCM','Nelder-Mid, random initial','sepAGCM');
set(LL,'Position',[0.5560    0.7439    0.4385    0.1494]);
set(gca,'fontsize',15);
xlabel('Time')
axis tight;

f = getframe(gcf);
imwrite(f.cdata,fullfile('Output_Compare',['ComparePeaks_' filename  '_.png']));