clear variables;close all;

dx = 1;
x0 = 1;
xn = 30;
x = x0:dx:xn;
nx = length(x);

interface = 5;

H = 3;
fz1 = @(x) (H+.01)*ones(size(x)) - 50;
fz2 = @(x) H*heaviside(x-round(1*x(end)/4)) - 50;
% fz2 = @(x) 3*ones(size(x)) - 50;
fz3 = @(x) 0*ones(size(x)) - 50.01;
Z = fz1(x);

sou = [x0 0];
rec = x(1:end);
rec = [rec' zeros(length(rec),1)];

nr = size(rec,1);

vp = [1000 1000 1000 1000 1000];
horizon = [];
for k = 1:3
    Z = eval(['fz' num2str(k) '(x);']);
    temp = struct('dx',dx,'nx',nx,'x0',x0,'Z',Z(:));
    horizon = cat(1,horizon,temp);
end
Model.interface = interface;
Model.horizon = horizon;
Model.vp = vp;
Model.Approx.type = 'normalEq';
Model.Approx.n_points = 2;
Model.Approx.order = 1;
Model.Approx.lambda = .1;
Model.Approx.deps_x = .1;
Model.Approx.deps_y = .1;
H = 2;
Model.code = [1:H, (H-1):-1:1];
Model.options = optimoptions('fminunc','GradObj','on',...
        'Display','notify','DerivativeCheck','off','Algorithm', 'quasi-newton');

[ray,time,l] = init_model_2D(sou,rec,Model);
%%
% subplot(311)
% plot(time)
% subplot(312)
% plot(l)
% subplot(3,1,3)
plot(rec(:,1),rec(:,2),'^k');hold on;
ZA = [];
for k = 1:nr
    curray = ray{k};
    plot(curray(:,1),curray(:,2),'k');
    ZA = cat(1,ZA,[curray(3,1) curray(3,2)]);
end
% plot(Z);
for k = 1:3
    Z = eval(['fz' num2str(k) '(x);']);
    plot(Z);
end
hold on;
plot(ZA(:,1),ZA(:,2))

set(gca,'xtick',x)
% axis equal