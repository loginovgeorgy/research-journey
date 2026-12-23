clear variables;
close all;
C=4;
% t=linspace(-100,100,512);dt=t(2)-t(1);
% tmp=[1,0.016,0.8,0,0.82566,0.06,0.3]; %a
% tmp=[1,.0025,0,.5,40,0,pi/4]; %b
t=linspace(0,10,512);dt=t(2)-t(1);
% tmp=[1,10, .6, 5, 10, 5, 0];
tmp=[1,0.0025,0,0,0.5,0,0]; %c
% tmp=[1,0.0025,0.8,0,0.5,0.015,0]; %e
alpha=tmp(2);
beta=tmp(3);
tau=tmp(4);

SNR=.01;
filename = [num2str(tmp(2)) '_' num2str(tmp(3)) '_' num2str(tmp(4))...
    '_' num2str(tmp(5)) '_' num2str(tmp(6)) ...
    '_time_' num2str(min(t)) '_' num2str(max(t)) '_dt_' num2str(dt) '_SNR_' num2str(SNR)];
% [~,it]=max(abs(Ep));
% p0=[.1 0 t(it)];
% [p1,fval1]= fminsearch(@(p) getTheP(p,Ap,t),p0);
% OPT = optimset('fminunc');
% OPT.GradObj = 'off';
% [p2,fval2] = fminunc(@getTheP,p0,OPT,Ap,t);
[Ap,Ep,Fp] = F_Signal(t,tmp);
Ap = Ap + randn(size(t))*SNR;
%%
maxIter=100;
maxRes=0.2;
minResChange=eps;
[APP,OUT,RES,para] = sepAGCM_test(Ap,maxRes,minResChange,maxIter,eps);
para=fliplr(para);
maxIter=size(para,2);
disp(maxIter)
%%
close all;
figure('position',[688 33 675 665],'color',[1 1 1]);
subplot(311)
plot(1:maxIter,para(2,:),'k');hold on;
plot([1 maxIter],alpha*ones(2,1),'r');
set(gca,'fontsize',15)
axis tight;
title('alpha')

subplot(312)
plot(1:maxIter,para(3,:),'k');hold on;
plot([1 maxIter],beta*ones(2,1),'r');
set(gca,'fontsize',15)
axis tight;
title('beta')
ylabel('Value');

subplot(313)
plot(1:maxIter,t(para(4,:)),'k');hold on;
plot([1 maxIter],tau*ones(2,1),'r');
axis tight;
set(gca,'fontsize',15)
title('tau')
xlabel('Iteration');
f = getframe(gcf);
imwrite(f.cdata,fullfile('Output_AGCM',['Parameters_' filename  '_.png']))
%%
close all;
figure('color', [1 1 1 ],'position',[688    33   675   665]);
subplot(121)
plot(1:maxIter,OUT(:,1),'k');
axis tight;
set(gca,'fontsize',15)
xlabel('Iteration');
title('Residual');

subplot(122)
plot(1:maxIter,OUT(:,2),'k');
axis tight;
set(gca,'fontsize',15)
xlabel('Iteration');
title('delta Residual');
f = getframe(gcf);
imwrite(f.cdata,fullfile('Output_AGCM',['Residual_' filename  '_.png']))
%%
close all
figure('color',[1 1 1],'Position',[688    33   675   665]);
plot(t,Ap,'k');hold on;
ddd=repmat(t(para(4,:)),2,1);
ddd=[ddd; nan(1,maxIter)];
ddd=reshape(ddd,1,[]);
amp=[ones(1,maxIter);-ones(1,maxIter)];
amp=[amp;nan(1,maxIter)];
amp=reshape(amp,1,[]);
plot(ddd,.5*amp,'b');

plot([tau tau],[-1 1],'r','linewidth',2);
disp(std(t(para(4,:))));
set(gca,'fontsize',15);
xlabel('Time');
axis tight;
f = getframe(gcf);
imwrite(f.cdata,fullfile('Output_AGCM',['APeaks_' filename  '_.png']))
%%
close all
figure('color',[1 1 1],'Position',[688    33   675   665]);
plot(t,Ep,'--k','linewidth',2);hold on;
plot([tau tau],[0 1],'r','linewidth',2);hold on;

FROM=1;
TO=maxIter;
FROM=maxIter;
TO=FROM;
color=colormap(bone(round(1.5*maxIter)));
for k=FROM:TO
%     plot([t(para(4,k)) t(para(4,k))],[0 .5],'color',color(k,:),'linewidth',2);hold on;
%     text(t(para(4,k)),0.6,num2str(k));
    plot(t,APP(:,k),'color',color(k,:));hold on;
end
set(gca,'fontsize',15);
xlabel('Time');
axis tight;


f = getframe(gcf);
imwrite(f.cdata,fullfile('Output_AGCM',['Envelopes_' filename  '_.png']))
% % plot(t,Ap,'k');hold on;
% plot(t,Ep,'r');hold on;
% plot(t,approx,'k');
% % plot(t,abs(Ap),'b');hold on;
% % plot(t,abs(d),'k');
% % plot(t,Ep,'r');
% axis square tight;
