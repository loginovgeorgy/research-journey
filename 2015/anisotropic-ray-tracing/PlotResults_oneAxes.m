% Отрисовка рез-тов инверсии для 6-ти систем наблюдений.
% Удобнее всего было нарисовать их в одной axes, а не на разных subplot
%
%% Последовательно загружаются структуры моделей, в которых есть:
% IterNum - сколько раз была посчитана инверсия для каждого источника
% Model - структура в которой указаны: скорость, приемники, источники, время пробега, отр. границы
% Tnoise - стд случайного гауссова шума вносимого в исходный времена, в секундах
% sigma - стд для источников по результатам многократной инверсииб в км
% tempSou - координаты всех рез-тов инверсии
% x02 - стд для случайного гауссового шума для стартового положения источника при инверсии
% x01 - не исползовался.

close all;
clear all;
type='_wideS2'; % для 540 источников
% type='_wideS'; % для 200 источников
CasesNames={'shortArray';'shortArray_w100';'shortArray_w300';'wideArray';'wideArray_w100';'wideArray_w300'};
%% сетка источников, для которой считалась инверсия
% сетка для 540 источников 
NumS=30;
sY=linspace(0,1.99,NumS);
[sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);

% % сетка для 200 источников 
% NumS=20;
% sY=linspace(0,1.99,NumS);
% [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.5:.49,sY);
% CasesNames={'shortArray';'shortArray_w100';'shortArray_w300eachS_separate';'wideArray';'wideArray_w100';'wideArray_w300'};
%% интерполяция для более гладкого рисунка
NumS2=400; 
Yq=linspace(0,1.99,NumS2);
[Xq1,Yq1]=meshgrid(0:(Yq(2)-Yq(1))*.4:.49,Yq);

%% отрисовка
Kr=1000; % множитель из км в м для стд источников
maxS=zeros(6,1);
minS=zeros(6,1);
aX=[0 .8 1.6 0 .8 1.6];
aY=[0 0 0 2.5 2.5 2.5];

aX=[0 0 0 0 0 0];
aY=[0 0 0 0 0 0];
DDD=[];
for k=3:3
    S=load([CasesNames{k} type '.mat']);
    
    Sig2 = reshape(S.sigma,size(sX))*Kr; % 1000 - чтобы было в метрах
    Sig1 = interp2(sX,sY,Sig2,Xq1,Yq1);
    Xq=reshape(Xq1(~isnan(Sig1)),NumS2,[]);
    Yq=reshape(Yq1(~isnan(Sig1)),NumS2,[]);
    Sig2=reshape(Sig1(~isnan(Sig1)),NumS2,[]);
    maxS(k)=max(Sig2(:));
    minS(k)=min(Sig2(:));
%     H(k)=subplot(2,3,k);
    surf(Xq+aX(k),Yq-aY(k),zeros(size(Xq))+min(S.Model.Reciever(:,3)),Sig2,'edgecolor','none');hold on;
    plot3(S.Model.Reciever(:,1)+aX(k),S.Model.Reciever(:,2)-aY(k),S.Model.Reciever(:,3),'^k','markerfacecolor','k','markersize',15);
    plot([min(Xq(:)) min(Xq(:)) max(Xq(:)) max(Xq(:)) min(Xq(:))]+aX(k),...
        [min(Yq(:)) max(Yq(:)) max(Yq(:)) min(Yq(:)) min(Yq(:))]-aY(k),'k')
%     plot3(S.tempSou(:,1)+aX(k),S.tempSou(:,2)-aY(k),S.tempSou(:,3),'ob')%%
end
axis equal tight
%% параметры отображения
Ac=gray;
colormap(gca,flipud(Ac));
caxis(gca,[min(minS(:)) max(maxS(:))]);
% axis square tight
set(gcf,'color',[1 1 1]);
xlabel('X, км')
ylabel('Y, км')
zlabel('Z, км')
set(gca,'xtick',0:.1:2,'ytick',-2.5:.5:2,'gridlinestyle','none')
set(gca,'xticklabel',{'0';'0.1';'0.2';'0.3';'0.4'},'yticklabel',{'0';'0.5';'1';'1.5';'2'})
view(0,90)
h = colorbar;
ylabel(h, 'Среднеквадратическое отклонение, м')
set(gca,'fontsize',10)
% F=getframe(gcf);
% imwrite(F.cdata, 'myPeaks4.png')
% saveas(gcf,'Inversio','eps')