clear variablse;close all;
dt=.00025;Ns=2048;
t=(0:(Ns-1))*dt;
t=t-mean(t);
t0=256*dt;
f=500;
% S=(1-2*pi*pi*f*f*(t-t0).^2).*exp(-pi*pi*f*f*(t-t0).^2)+...
%     .05*rand(size(t));
p = [1,5000,.001,t0,f,500,pi/4];
S = p(1)*exp(-p(2)*(1-p(3)*tanh( 4*(t-p(4)) )).*((t-p(4)).^2)).*...
    cos(p(5)*(t-p(4))+p(6)*(t-p(4)).^2+p(7));

S=S+randn(size(S))*.1;
T =(1/f);beta=.2;
sta=round(T/dt);lta=7*round(T/dt);
STA=ones(sta,1)/sta;LTA=ones(lta,1)/lta;

nh=10;

H=log10(abs(S(1:end-1)).*filter(ones(nh,1)/nh,1,abs(diff(S))));
D_H=F_EPS(H,50);

% plot(D_H)
%%
MER=filter(STA,1,S.^2)./(circshift((filter(STA,1,S.^2)'+beta),sta)');
MER(1:sta+1)=0;MER(end-sta:end)=0;
D_MER=(abs(S).*MER).^3;

STALTA=filter(STA,1,S.^2)./(filter(LTA,1,S.^2)+beta);
STALTA(1:lta+1)=0;
D_STALTA=filter(lta,1,abs(diff((STALTA))));

figure('name','STALTA');
subplot(311)
plot(t,S);axis tight;hold on;
plot([t0 t0],[-1 1],'r')
subplot(312)
plot(t,smooth(STALTA));axis tight;hold on;
plot([t0 t0],[0 1]*max(STALTA),'r')
subplot(313)
plot(t(1:end-1),(D_STALTA));axis tight;hold on;
plot([t0 t0],[0 1]*max(D_STALTA),'r')

figure('name','MER');
subplot(311)
plot(t,S);axis tight;hold on;
plot([t0 t0],[-1 1],'r')
subplot(312)
plot(t,(MER));axis tight;hold on;
plot([t0 t0],[0 1]*max(MER),'r')
subplot(313)
plot(t,(D_MER));axis tight;hold on;
plot([t0 t0],[0 1]*max(D_MER),'r')

figure('name','H');
subplot(311)
plot(t,S);axis tight;hold on;
plot([t0 t0],[-1 1],'r')
subplot(312)
plot(t(1:length(H)),H);axis tight;hold on;
plot([t0 t0],[0 1]*max(H),'r')
subplot(313)
plot(t(1:length(D_H)),(D_H));axis tight;hold on;
plot([t0 t0],[0 1]*max(D_H),'r')