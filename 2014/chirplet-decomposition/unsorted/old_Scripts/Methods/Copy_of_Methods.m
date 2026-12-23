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
STALTA=F_Detection(S,'STALTA','yes',20,100,.02,20);
MER=F_Detection(S,'MER','yes',20,.02,20);
EM=F_Detection(S,'EM','yes',20);

figure('name','STALTA');
subplot(211)
plot(t,S);axis tight;hold on;
plot([t0 t0],[-1 1],'r')
subplot(212)
plot(t(1:end-1),(STALTA));axis tight;hold on;
plot([t0 t0],[0 1]*max(STALTA),'r')

figure('name','MER');
subplot(211)
plot(t,S);axis tight;hold on;
plot([t0 t0],[-1 1],'r')
subplot(212)
plot(t,(MER));axis tight;hold on;
plot([t0 t0],[0 1]*max(MER),'r')

figure('name','H');
subplot(211)
plot(t,S);axis tight;hold on;
plot([t0 t0],[-1 1],'r')
subplot(212)
plot(t(1:length(H)),(H));axis tight;hold on;
plot([t0 t0],[0 1]*max(H),'r')