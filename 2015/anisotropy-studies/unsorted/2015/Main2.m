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
SIGNS=[-1,1,1];
Sou=[0 100];
percs=[2 5 10 20 -2 -5 -10 -20]; % На сколько процентов изменять параметры
for k=4:length(percs)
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
%%
f1=Indicatrice2D(Cij_20prPl,ro,920);
f2=ThomsenApproach(ANI,920);
%%
close all;
figure('name',['Cases_' num2str(cases),'; Percents_' num2str(percents)],'color',[1 1 1],'Units','normalized ','position',[0 0 1 1]);
uicontrol('style','text','string',['Cases: ' num2str(cases),';  Percents:' num2str(percents), '; Thompsen: '...
    num2str(ANI)],'backgroundcolor',[1 1 1],...
    'Units','normalized ','position',[0 .95 1 .05])
subplot(2,2,1)
plot(f1.PhindP(1,:),f1.PhindP(3,:),'--m');hold on
plot(f1.PhindSV(1,:),f1.PhindSV(3,:),'--r');hold on
plot(f1.PhindSH(1,:),f1.PhindSH(3,:),'--b');hold on

plot(f1.RindP(1,:),f1.RindP(3,:),'k');hold on
plot(f1.RindSV(1,:),f1.RindSV(3,:),'r');hold on
plot(f1.RindSH(1,:),f1.RindSH(3,:),'b');hold on

legend('Phase_{P}','Phase_{SV}','Phase_{SH}','Ray_{P}','Ray_{SV}','Ray_{SH}','location','BestOutside')
plot(sin(0:.1:(2*pi))*Vp,cos(0:.1:(2*pi))*Vp,'--k');hold on
axis equal;
axis([-5.5 5.5 -5.5 5.5]);grid on;
xlabel('km/s');ylabel('km/s')
title('Velocity')

subplot(2,2,3)
plot(f1.PhindP(1,:),f1.PhindP(3,:),'--m');hold on
plot(f1.PhindSV(1,:),f1.PhindSV(3,:),'--r');hold on
plot(f1.PhindSH(1,:),f1.PhindSH(3,:),'--b');hold on

plot(f2.RindP(1,:),f1.RindP(3,:),'k');hold on
plot(f2.RindSV(1,:),f1.RindSV(3,:),'r');hold on
plot(f2.RindSH(1,:),f1.RindSH(3,:),'b');hold on

legend('Phase_{P}','Phase_{SV}','Phase_{SH}','Ray_{P}','Ray_{SV}','Ray_{SH}','location','BestOutside')
plot(sin(0:.1:(2*pi))*Vp,cos(0:.1:(2*pi))*Vp,'--k');hold on
axis equal;
axis([-5.5 5.5 -5.5 5.5]);grid on;
xlabel('km/s');ylabel('km/s')
title('Velocity')

subplot(2,2,2)
% plot(f1.betta,f1.thPp*180/pi,'k');hold on
plot(f1.betta,f1.thSHp*180/pi,'k');hold on
axis([0 pi 0 180]);
xlabel('Deg');ylabel('Deg')
set(gca,'xtick',0:pi/12:pi)
set(gca,'xticklabel',ceil((0:pi/12:pi)*180/pi))
grid on;title('a(n)')

subplot(2,2,4)
plot(f1.betta,(f1.thPp-f1.betta)*180/pi,'k');hold on
axis([0 pi -10 10]);
xlabel('Deg');ylabel('Misfit, Deg')
set(gca,'xtick',0:pi/12:pi)
set(gca,'xticklabel',ceil((0:pi/12:pi)*180/pi))
grid on;title('a(n)-n')
drawnow
f=getframe(gcf); 
imwrite(f.cdata,[Fname '_1_.png']);
close all;


figure('name',['Cases_' num2str(cases),'; Percents_' num2str(percents)],'color',[1 1 1],'Units','normalized ','position',[0 0 1 1]);
uicontrol('style','text','string',['Cases: ' num2str(cases),'; Percents:' num2str(percents), '; Thompsen: '...
    num2str(ANI)],...
    'Units','normalized ','position',[0 .95 1 .05],'backgroundcolor',[1 1 1]);
% XLIM=[0 f1.betta(end)];
XLIM=[0 pi];

subplot(2,2,1)
plot(f1.betta,(f1.RP-f2.RP)*1000,'k');hold on
plot(f1.betta,(f1.RSV-f2.RSV)*1000,'r');hold on
plot(f1.betta,(f1.RSH-f2.RSH)*1000,'b');hold on

grid on;
title('\delta V')
xlabel('Deg');ylabel('Misfit, m/s')
set(gca,'xtick',0:pi/12:f1.betta(end))
set(gca,'xticklabel',ceil((0:pi/12:f1.betta(end))*180/pi))
axis([XLIM -100 350]);
legend('P','SV','SH','location','best');


subplot(2,2,2)
dSV=(f1.thSVr-f1.betta);
plot(f1.betta,(f1.thPr-f1.betta)*180/pi,'k');hold on
plot(f1.betta,dSV*180/pi,'r');hold on
plot(f1.betta,(f1.thSHr-f1.betta)*180/pi,'b');hold on
xlabel('Deg');ylabel('Misfit, Deg')
set(gca,'xtick',0:pi/12:f1.betta(end))
set(gca,'xticklabel',ceil((0:pi/12:f1.betta(end))*180/pi))
title('m(n)-n')
axis([XLIM -40 40]);
grid on;

subplot(2,2,3)
plot(f1.betta,(f1.thPr)*180/pi,'k');hold on
plot(f1.betta,f1.thSVr*180/pi,'r');hold on
plot(f1.betta,(f1.thSHr)*180/pi,'b');hold on
axis([0 pi 0 180]);
% axis tight
xlabel('Deg');ylabel('\Theta, Deg')
set(gca,'xtick',0:pi/12:f1.betta(end))
set(gca,'xticklabel',ceil((0:pi/12:f1.betta(end))*180/pi))
title('m(n)')
grid on;
drawnow

subplot(2,2,4)
plot(tan(f2.betta),(f2.fiP),'k');hold on
plot(tan(f2.betta),f2.fiSV,'r');hold on
plot(tan(f2.betta),(f2.fiSH),'b');hold on
% axis([0 pi 0 180]);
axis tight
xlabel('tan(\Theta)');ylabel('tan(\phi)')
% set(gca,'xtick',0:pi/12:f1.betta(end))
% set(gca,'xticklabel',ceil((0:pi/12:f1.betta(end))))
title('tan(m(n))')
grid on;
drawnow

                % restore original unit
f=getframe(gcf); 
imwrite(f.cdata,[Fname '_2_.png']);
% print(gcf,'-djpeg',[Fname '_2_.jpeg']);
% set(gcf, 'font', 20);
% close all;
end
