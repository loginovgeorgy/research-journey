clear variables
close all
%  clearvars -except sec
dt=.05;
Time=(1:1001)*dt;
Time=Time';
tau=500*dt;
alfap=1;
omega0p=.4;
sig=exp(-alfap*omega0p*(Time-tau).^2).*sin(2*pi*omega0p*(Time-tau));

SNR = (0/100); % соотношение сигнал/помеха (signal to noise ratio) в процентах
noise=SNR*max(abs(sig(:)))*randn(size(sig));
sig_with_noise=noise+sig;

ns=10;
nl=100;
betta=0.2; % нормирующая константа
STALTA1=filter(ones(1,ns)/ns,1,sig_with_noise.^2)./...
    (betta+filter(ones(1,nl)/nl,1,sig_with_noise.^2));
STALTA1(1:(nl-1))=0;
% STALTA2=zeros(size(sig_with_noise));
% for n=nl:length(sig_with_noise)
%         STALTA2(n)=(sum(sig_with_noise((n-ns+1):n).^2)/ns)/...
%         (betta+sum(sig_with_noise((n-nl+1):n).^2)/nl);
% end
NT=length(sig_with_noise);
MER2_right=zeros(NT,1);
MER2_left=zeros(NT,1);
for n=nl:NT
    MER2_left(n)=(sum(sig_with_noise((n-nl+1):n).^2)/nl);
end
for n=1:(NT-nl)
    MER2_right(n)=(sum(sig_with_noise(n:(n+nl-1)).^2)/nl);
end
%%
% MER1_1=(circshift(filter(ones(1,nl)/nl,1,sig_with_noise.^2),-(nl-1)));
MER1_left=filter(ones(1,nl)/nl,1,sig_with_noise.^2);
MER1_right=circshift(MER1_left,-nl+1);
E1=MER1_right./(MER1_left+.2);
E2=MER1_left./(MER1_right+.2);
E1([1:(nl-1),end-nl+1:end])=0;
E2([1:(nl-1),end-nl+1:end])=0;
subplot(311)
plot(Time,E1,'k');hold on;
plot(Time,E2,'r');hold on;
plot([tau tau],[0 1]*max(E1),'b')
axis tight;
subplot(312)
DE1=(abs(sig_with_noise).*E1).^3;
DE2=(abs(sig_with_noise).*E2).^3;
plot(Time,DE1,'k');hold on;
plot(Time,DE2,'r');hold on;
plot([tau tau],[0 1]*max(DE1),'b')

axis tight;
subplot(313)
plot(Time,sig_with_noise,'k');hold on;
plot([tau tau],[0 1]*max(sig_with_noise),'b');
axis tight;