clear variables;close all;

dx = .1;
x0 = 0;
xn = 3000;
x = x0:dx:xn;
nx = length(x);

f = 0.003;
Z = -1000+150*sin(pi/2+f*x);

interface = 5;
% Z = zeros(size(x)) - 50;
% Z(10:end) = -30;

sou = [1500 -500];
rec = 500:50:2500;
% rec = [500 550 600];
rec = [rec' zeros(length(rec),1)-500];

nr = size(rec,1);

vp = [2000 2000];
horizon = struct('dx',dx,'nx',nx,'x0',x0,'Z',Z(:));
Model.interface = interface;
Model.horizon = horizon;
Model.vp = vp;
Model.Approx.type = 'normalEq';
Model.Approx.n_points = 1;
Model.Approx.order = 2;
Model.Approx.lambda = 0;
Model.Approx.deps_x = .01;
Model.Approx.deps_y = .01;
H = 1;
Model.code = [1:H, (H-1):-1:1];
Model.options = optimoptions('fminunc','GradObj','on',...
        'Display','notify','DerivativeCheck','off','Algorithm', 'quasi-newton','TolPCG',.001,...
        'TolFun',1e-12,'MaxIter',4000,'TolX',1e-12);

[ray,time,l] = init_model_2D(sou,rec,Model);
%%
subplot(211)
plot(time)
% subplot(312)
% plot(l)
subplot(2,1,2)
plot(rec(:,1),rec(:,2),'^k');hold on;
ZA = [];
for k = 1:nr
    curray = ray{k};
    plot(curray(:,1),curray(:,2),'k');
    ZA = cat(1,ZA,[curray(2,1) curray(2,2)]);
end
plot(x,Z);
hold on;
plot(ZA(:,1),ZA(:,2))
%%
xc = linspace(x0,xn,50);
for k = 1:length(xc)
    [xyz(k,:), dzdx(k)] = point_approximation_2D(Model.Approx,xc(k),Model.horizon);
end
plot(xyz(:,1),xyz(:,2));hold on
% quiver(xyz(:,1),xyz(:,2),xyz(:,1),dzdx')

%%
% figure;
% n2t = @(x) x./repmat(reshape(max(abs(reshape(x,[],size(x,2)))),1,[]),size(x,1),1);
% path = 'data';
% filename = 'xsou_1500_ysou_500_vx.mat';
% temp = load(fullfile(path,filename));
% data = n2t(temp.data);
% % data(1:500,:) = 0;
% t = round([linspace(570,70,1000),linspace(70,570,1001)]);
% for k = 1:size(data,2)
%     data(1:t(k),k) = 0;
% end
% imagesc([500 2500],[0 2499]*1e-3,(data));colormap(gray);hold on;
% plot(rec(:,1)-50,time/10)
% set(gca,'ylim',[0.3391    0.8750])
% set(gca,'clim',[-.1 .1])