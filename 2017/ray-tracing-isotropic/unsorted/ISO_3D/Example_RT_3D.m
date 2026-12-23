clear variables;
close all;

addpath(genpath('sub'));
% Velocity = [P-wave, S-wave]
Velocity = [2500 1362.09004410401;3000 1634.31642550196;3500 1847.81057836678];
% Bound = [A B C D] границы слоев задаются уравнением плоскости
% Ax + By + Cz + D = 0, D - глубина границы
Bound = [...
    0 0 1 200;...
    0 0 1 400;];
% 
% vp = ones(600,600)*Velocity(1, 1);
% vs = ones(600,600)*Velocity(1, 2);
% for k =1:2
%     for x = 1:600
%     z = round(F_FlatS2(0,x,Bound(k,:)));
%     vp(z:end, x) = Velocity(k+1, 1);
%     vs(z:end, x) = Velocity(k+1, 2);
%     end
% end
% Source = [x y z];
Source = [0 300 10];
% Receiver = [x y z];
Receiver = [0*ones(600,1) 600*ones(600,1) linspace(0,600,600)'];

Model = struct('Velocity',Velocity,'Bound',Bound,'Receiver',Receiver,'Source',Source);

Model = F_RT_ISO_3D(Model);
A_Plot_Model(Model);
DT = 0.5e-3;
load('fd_flat_s2.mat')
%%
cx = datax;
cx = 5*cx / max(abs(cx(:)));
cx(cx<-1) = -1;
cx(cx>1) = 1;
cy = datay;
cy = 5*cy / max(abs(cy(:)));
cy(cy<-1) = -1;
cy(cy>1) = 1;
as = subplot(131);

imagesc(vp); hold on;

plot(Source(2), Source(3), 'pr', 'markersize', 10)

for r = 1:40:length(Model.Ray)
    tmp = [Source;Model.Ray{r, 1}; Model.Receiver(r,:)];
    plot(tmp(:,2),tmp(:,3), 'r');hold on;
    tmp = [Source;Model.Ray{r, 2}; Model.Receiver(r,:)];
    plot(tmp(:,2),tmp(:,3), 'b');hold on;
    plot(Model.Receiver(r,2), Model.Receiver(r,3), '^k', 'markersize', 10)
end
axis off
colormap(as,gray())
set(gca,'ydir', 'normal')
set(gca, 'xlim', [250, 600])
as = subplot(132);
imagesc(cx'); hold on
% colormap(as,redblue())
colormap(as,gray())
plot(Model.Time(:,1)/DT, 1:600, 'r', 'linewidth', 2)
plot(Model.Time(:,2)/DT, 1:600, 'b', 'linewidth', 2)
set(gca, 'xlim', [200, 800])
title('CX')
axis off
set(gca,'ydir', 'normal')
subplot(133)
imagesc(cy'); hold on
set(gcf,'color', [1,1,1])
colormap(gray())
plot(Model.Time(:,1)/DT, 1:600, 'r', 'linewidth', 2)
plot(Model.Time(:,2)/DT, 1:600, 'b', 'linewidth', 2)
title('CZ')
axis off
set(gca, 'xlim', [200, 800])
set(gca,'ydir', 'normal')