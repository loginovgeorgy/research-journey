close all;clear variables;
t=linspace(-100,100,512);
tmp=[...
    1,0.01,  0, 0,   0.5, 0,     0;...
    1,0.01,  0, 0.5, 0.5, 0,   pi/4;...
    1,0.0025,0, 0,   0.5, 0,     0;...
    1,0.0025,0, 0.8, 0.5, 0,     0;...
    1,0.0025,0, 0,   0.5, 0.015, 0];
% tmp=[...
%     1,0.01,  0, 0,   0.5, 0,     0;...
%     1,0.0025,0, 0,   0.5, 0.015, 0];

maxRes=.05;
String={'A)';'B)';'C)';'D)';'E)'};
% 
% for k=1:size(tmp,1)
%     p=tmp(k,:);
%     S=F_Signal(t,p);
%     [A,p,R,maxiter]=sepAGCM(S,maxRes);
%     subplot(size(tmp,1),1,k)
%     plot(t,S,'k');hold on;
%     plot(t,A,'r');
%     %     plot(t([p(4) p(4)]),[-1 1]*.4,'b')
%     set(gca,'fontsize',12,'ytick',[]);
%     title(String{k})
%     axis tight;
% end
% set(gcf,'color',[1 1 1]);
% subplot(size(tmp,1),1,k)
% xlabel('Time');
%% Detection S
EPS='no';
SNR=.2;
figure;
subplot(2,2,1)
p=tmp(1,:);
S=F_Signal(t,p)+SNR*randn(size(t));
plot(t,S,'k');hold on;
set(gca,'fontsize',12,'ytick',[]);
title(String{1})
axis tight;


subplot(2,2,3)
D=F_Detection(S,'STALTA',EPS,40,100,0.2,30);
plot(t(1:length(D)),D/max(D),'color',[.8 0 0]);hold on
D=F_Detection(S,'MER','yes',40,0.2);
plot(t(1:length(D)),D/max(D),'color',[0 0 .8]);
set(gca,'fontsize',12,'ytick',[]);
axis tight;
xlabel('Time')

subplot(222)
p=tmp(5,:);
S=F_Signal(t,p)+SNR*randn(size(t));
plot(t,S,'k');hold on;
set(gca,'fontsize',12,'ytick',[]);
title(String{5})
axis tight;


subplot(224)
D=F_Detection(S,'STALTA',EPS,30,100,0.2,30);
plot(t(1:length(D)),D/max(D),'color',[.8 0 0]);hold on
D=F_Detection(S,'MER','yes',40,0.2);
plot(t(1:length(D)),D/max(D),'color',[0 0 .8]);
set(gca,'fontsize',12,'ytick',[]);
axis tight;
xlabel('Time')
set(gcf,'color',[1 1 1]);
%% Detection A
figure;
subplot(2,2,1)
p=tmp(1,:);
S=F_Signal(t,p)+SNR*randn(size(t));
plot(t,S,'k');hold on;
[S]=sepAGCM(S,maxRes);
plot(t,S,'r');
set(gca,'fontsize',12,'ytick',[]);
title(String{1})
axis tight;


subplot(2,2,3)
D=F_Detection(S,'STALTA',EPS,40,100,0.2,30);
plot(t(1:length(D)),D/max(D),'color',[.8 0 0]);hold on
D=F_Detection(S,'MER',EPS,40,0.2);
plot(t(1:length(D)),D/max(D),'color',[0 0 .8]);
set(gca,'fontsize',12,'ytick',[]);
axis tight;
xlabel('Time')
subplot(222)
p=tmp(5,:);
S=F_Signal(t,p)+SNR*randn(size(t));
plot(t,S,'k');hold on;
[S]=sepAGCM(S,maxRes);
plot(t,S,'r');
set(gca,'fontsize',12,'ytick',[]);
title(String{5})
axis tight;


subplot(224)
D=F_Detection(S,'STALTA',EPS,30,100,0.2,30);
plot(t(1:length(D)),D/max(D),'color',[.8 0 0]);hold on
D=F_Detection(S,'MER','yes',40,0.2);
plot(t(1:length(D)),D/max(D),'color',[0 0 .8]);
set(gca,'fontsize',12,'ytick',[]);
axis tight;
xlabel('Time')
set(gcf,'color',[1 1 1]);

%% Peaking
figure;
subplot(2,1,1)
p=tmp(1,:);
S=F_Signal(t,p)+SNR*randn(size(t));
plot(t,S,'k');hold on;
plot([p(4) p(4)],[-1 1],'m','linewidth',2)

D=F_Detection(S,'STALTA',EPS,40,100,0.2,30);
[~,iss]=max(D);
plot(t([iss iss]),[-1 1]*.4,'color',[.8 0 0],'linewidth',2,'linestyle','-.');hold on
D=F_Detection(S,'MER',EPS,40,0.2);
% [~,iss]=max(D);
iss=find(D>1,1,'first');
plot(t([iss iss]),[-1 1]*.4,'color',[0 0 .8],'linewidth',2,'linestyle','-.');hold on
[S]=sepAGCM(S,maxRes);
D=F_Detection(S,'STALTA',EPS,40,100,0.2,30);
[~,iss]=max(D);
plot(t([iss iss]),[-1 1]*.4,'color',[.8 0 0],'linewidth',2);hold on
D=F_Detection(S,'MER','yes',40,0.001);
% [~,iss]=max(D);
iss=find(D>.1,1,'first');
plot(t([iss iss]),[-1 1]*.4,'color',[0 0 .8],'linewidth',2);hold on
set(gca,'fontsize',12,'ytick',0);
axis tight;
grid on;
title(String{1})

subplot(2,1,2)
p=tmp(5,:);
S=F_Signal(t,p)+SNR*randn(size(t));
plot(t,S,'k');hold on;
plot([p(4) p(4)],[-1 1],'m','linewidth',2)
D=F_Detection(S,'STALTA',EPS,40,100,0.2,30);
[~,iss]=max(D);
plot(t([iss iss]),[-1 1]*.4,'color',[.8 0 0],'linewidth',2,'linestyle','-.');hold on
D=F_Detection(S,'MER','yes',40,0.001);
% [~,iss]=max(D);
iss=find(D>1,1,'first');
plot(t([iss iss]),[-1 1]*.4,'color',[0 0 .8],'linewidth',2,'linestyle','-.');hold on
[S]=sepAGCM(S,maxRes);

D=F_Detection(S,'STALTA',EPS,40,100,0.2,30);
[~,iss]=max(D);
plot(t([iss iss]),[-1 1]*.4,'color',[.8 0 0],'linewidth',2);hold on
D=F_Detection(S,'MER','yes',40,0.001);
iss=find(D>1,1,'first');
plot(t([iss iss]),[-1 1]*.4,'color',[0 0 .8],'linewidth',2);hold on
set(gca,'fontsize',12,'ytick',0);
axis tight;
grid on;
title(String{5})
set(gcf,'color',[1 1 1]);
xlabel('Time');
