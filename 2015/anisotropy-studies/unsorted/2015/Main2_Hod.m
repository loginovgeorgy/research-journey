%Task
clear variables;close all;
addpath('Sub')
Vp=5.000;
Vs=2.000;
ro=2.500;

mu=ro*(Vs^2);
lambda=ro*((Vp^2)-2*(Vs^2));
Cij=IsoCij(lambda,mu);

% 1 - L; 2 - C; 3 - G; 4 - A; 5 - N
cases=[1,4,5]; % варианты
SIGNS=[1,1,1];
percs=[2 5 10 20 -2 -5 -10 -20]; % На сколько процентов изменять параметры

Sou=[0 -1];
recs=[linspace(.001,3,100)' linspace(0,0,100)'];
Azim=recs-repmat(Sou,100,1);
Azim=Azim./repmat(sqrt(sum(Azim.^2,2)),1,2);

Azim=(0:.5:60)*pi/180;
for k=1%:length(percs)
percents=SIGNS*(percs(k));
Cij_20prPl = AniCij(Cij,cases,percents);
ANI=Cij2Thomsen(Cij_20prPl,ro);
% Cij_20prPlT = Thomsen2Cij(ANI,ro);
Fname=['0' num2str(abs(percs(k)))];
if length(Fname)==2
    Fname=['0' Fname];
end
if percs(k)>0
    Fname=['+' Fname];
else
    Fname=['_' Fname];
end
figure('name',['Cases_' num2str(cases),'; Percents_' num2str(percents)],'color',[1 1 1],'Units','normalized ','position',[0 0 1 1]);
uicontrol('style','text','string',['Cases: ' num2str(cases),';  Percents:' num2str(percents), '; Thompsen: '...
    num2str(ANI)],'backgroundcolor',[1 1 1],...
    'Units','normalized ','position',[0 .95 1 .05])
f1=Indicatrice2D(Cij_20prPl,ro,100,Azim);
% f2=ThomsenApproach(ANI,100,Azim(end));
% RP=abs(Sou(2)./cos(f1.thPr));
RP=(Sou(2).*tan(pi/2-f1.thPr));
RSV=abs(Sou(2)./cos(f1.thSVr));
RSH=abs(Sou(2)./cos(f1.thSHr));
TP=RP./f1.RP;
% TP=sqrt(4*)
TSV=RSV./f1.RSV;
TSH=RSH./f1.RSH;
VefP=zeros(size(RSV));
VefSV=zeros(size(RSV));
VefSH=zeros(size(RSV));
for b=1:length(RSV)
    VefP(b) =  fminbnd(@(Ve) M_Veff(Ve,TP(1:b),RP(1:b)),.1,10);
    VefSV(b) = fminbnd(@(Ve) M_Veff(Ve,TSV(1:b),RSV(1:b)),.1,VefP(b));
    VefSH(b) = fminbnd(@(Ve) M_Veff(Ve,TSH(1:b),RSH(1:b)),.1,VefP(b));
%      fminsearch(@(x) myfun(x,a),[0,1]);
end
% 
%%
VefTP=(ANI(1)*(1+ANI(3)));
VefTSH=(ANI(2)*(1+ANI(5)));
VefTSV=(ANI(2)*(1+((ANI(1)^2)/(ANI(2)^2))*(ANI(3)+ANI(4))));
plot(RP*1000,(VefP-VefTP)*1000,'--m','linewidth',2);hold on;
plot(RSV*1000,(VefSV-VefTSV)*1000,'--r','linewidth',2);
plot(RSH*1000,(VefSH-VefTSH)*1000,'--b','linewidth',2);
axis tight;
axis([0 3000 -600 600])
title('V_{ray} - V_ef')
legend('P','SV','SH');
xlabel('Distance, m')
% f=getframe(gcf); 
% imwrite(f.cdata,[Fname '_V_.jpeg']);

% close all;
end
% plot(Sou(1),0,'*k');hold on;
% plot(Sou(1),-Sou(2),'*r');hold on;
% plot(R,zeros(size(R)),'-^k');
% plot(R,Time,'-ob');
% plot([min(R) max(R)],-[Sou(2) Sou(2)]/2,'k')
% axis tight;

