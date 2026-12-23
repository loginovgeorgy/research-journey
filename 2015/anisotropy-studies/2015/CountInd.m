%Task
clear variables;close all;
addpath('Sub')
Vp=4;
Vs=2.5;
ro=2.500;

mu=ro*(Vs^2);
lambda=ro*((Vp^2)-2*(Vs^2));

% ANI = [Vp Vs 0 0 0];
% ANI = [Vp Vs 0.05 -.05 0.05];
ANI = [Vp Vs 0.195 -.22 0.0];
Cij_20prPl = Thomsen2Cij(ANI,ro);
f1=Indicatrice2D(Cij_20prPl,ro,360,linspace(0,pi/2,360));
%%
figure('color',[1 1 1]);
% uicontrol('style','text',...
%     'FontUnits','Pixels ',...
%     'FontSize',14,...    
%     'string',sprintf('Vp = %.2f, Vs = %.2f, eps = %.2f, delta = %.2f, gamma = %.2f,',ANI),...
%     'backgroundcolor',[1 1 1],...
%     'Units','Pixels ','position',[10 5 400 40])
plot(f1.PhindP(1,:),f1.PhindP(3,:),'--m');hold on
plot(f1.PhindSV(1,:),f1.PhindSV(3,:),'--r');hold on
plot(f1.PhindSH(1,:),f1.PhindSH(3,:),'--b');hold on

plot(f1.RindP(1,:),f1.RindP(3,:),'k');hold on
plot(f1.RindSV(1,:),f1.RindSV(3,:),'r');hold on
plot(f1.RindSH(1,:),f1.RindSH(3,:),'b');hold on

text(0,-.9,sprintf('V_{p} = %.2f,  V_{s} = %.2f,  \\epsilon = %.2f,  \\delta = %.2f,  \\gamma = %.2f,',ANI),...
    'FontUnits','Pixels ',...
    'FontSize',16)

legend('Фазовая_{P}','Фазовая_{SV}','Фазовая_{SH}','Групповая_{P}','Групповая_{SV}','Групповая_{SH}','location','BestOutside')
plot(sin(0:.1:(2*pi))*Vp,cos(0:.1:(2*pi))*Vp,'--k');hold on
axis equal;
axis(Vp*[0 1.2 0 1.2]);grid on;
xlabel('км/с');ylabel('км/с')
title('Индикатриссы скоростей')

f=getframe(gcf); 
imwrite(f.cdata,'Strong.png');
% print(gcf,'-djpeg',[Fname '_2_.jpeg']);

