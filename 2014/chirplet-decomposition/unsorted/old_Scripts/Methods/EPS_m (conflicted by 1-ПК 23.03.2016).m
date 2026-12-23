clear all; close all;
t=linspace(-1,1,1024);
S=heaviside(t)+randn(size(t))*.1;

tnl=20;
nl=tnl/2;
H=zeros(1024,1);
for k=nl:length(S)-nl
    tmp=zeros(nl,1);
    for j=1:nl
        tmp(j)=std(S((k-nl:k)+j));
    end
    [~,iss]=min(tmp);
    H(k)=mean(S((k-nl:k)+iss));
end

D_H=abs(diff(H));
D_H([1:nl,end-nl:end])=0;
D=filter(ones(nl,1)/nl,1,S);
D2=smooth(S);
subplot(211)
plot(t,S);hold on;
plot(t,D,'r')
plot(t,H,'k');


subplot(212)
plot(t(1:end-1),abs(diff(S)));hold on;
plot(t(1:end-1),abs(diff(D)),'r')
plot(t(1:end-1),D_H,'k');