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

%% интерполяция для более гладкого рисунка
NumS2=50; 
Yq=linspace(0,1.99,NumS2);
[Xq,Yq]=meshgrid(0:(Yq(2)-Yq(1))*.4:.49,Yq);

%% отрисовка
Kr=1000; % множитель из км в м для стд источников
maxS=zeros(6,1);
minS=zeros(6,1);
H=zeros(6,1);

for k=1:6
    S=load([CasesNames{k} type '.mat']);
    Sig2 = reshape(S.sigma,size(sX))*Kr; % 1000 - чтобы было в метрах
    Sig2 = interp2(sX,sY,Sig2,Xq,Yq);
    
    maxS(k)=max(Sig2(:));
    minS(k)=min(Sig2(:));
    
    H(k)=subplot(2,3,k);
    
    surf(Xq,Yq,zeros(size(Xq))+min(S.Model.Reciever(:,3)),Sig2,'edgecolor','none');hold on;
    plot3(S.Model.Reciever(:,1),S.Model.Reciever(:,2),S.Model.Reciever(:,3),'^k','markerfacecolor','k','markersize',15);
    
    axis equal tight
    xlabel('X, км')
    ylabel('Y, км')
    zlabel('Z, км')
    set(gca,'xtick',0:.1:.4,'ytick',0:.5:2)
    view(0,90)
    
end

% параметры заливки. Задаем одинаковую для всех рисунков
% для caxis нельзя подать вектор из axis. поэтому цикл 
for k=1:6
    Ac=gray;
    colormap(H(k),flipud(Ac));
    caxis(H(k),[min(minS(:)) max(maxS(:))]);
end

% set(gcf,'color',[1 1 1],'position',[17    70   961   458]);
% CH=colorbar('peer',H(5),'position',[0.9102    0.2812    0.0248    0.4673]);
% ylabel(CH, 'Стандартное отклонение, м')
%% сохранить рисунок 
F=getframe(gcf);
imwrite(F.cdata, 'Inversion4FTPRI.png','bitdepth',16)
