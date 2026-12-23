clear variables;close all;

dx = 1;
dy = 1;
x0 = 1;
y0 = 1;
xn = 100;
yn = 100;

x = x0:dx:xn;
y = y0:dy:yn;

nx = length(x);
ny = length(y);

fz = @(x) ones(size(x))*50;
Z = fz(X);

sou = [nx*dx/2 ny*dy/2 0];
rec = x;
rec = [rec' zeros(length(rec),1) zeros(length(rec),1)];

nr = size(rec,1);

vp = [1000 1000];
horizon = struct('dx',dx,'dy',dy,'nx',nx,'ny',ny,'x0',x0,'y0',y0,'Z',Z(:));
Model.horizon = horizon;
Model.vp = vp;
Model.Approx.type = 'normalEq';
Model.Approx.n_points = 5;
Model.Approx.order = 2;
Model.Approx.lambda = 1;
Model.Approx.deps_x = 1;
Model.Approx.deps_y = 1;
H = 1;
Model.code = [1:H, (H-1):-1:1];
Model.options = optimoptions('fminunc','GradObj','on',...
        'Display','notify','DerivativeCheck','off','Algorithm', 'quasi-newton');

[ray,time] = init_model(sou,rec,Model);
%%
plot(rec(:,1),rec(:,3),'^k');hold on;
for k = 1:nr
    curray = ray{k};
    plot(curray(:,1),curray(:,3),'k');
end

%%
addpath(genpath('ray_tracing_testinit'))

SpeedImage = 1000*ones(101,101);
SourcePoint = [1;51];

T = msfm2d(SpeedImage, SourcePoint,0, true, true);

t0 = T(50,:);
% imagesc(T)
ref_point = [50*ones(1,101); 1:101;];
[T2,Y,y2] = msfm2d(SpeedImage, ref_point,t0, true, true);
plot(T2(1,:))