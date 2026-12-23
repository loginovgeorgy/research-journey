% clear variables;close all;

dx = 3;
dy = 3;
x0 = 0;
y0 = 0;

x = x0:dx:50;
y = y0:dx:50;

nx = length(x);
ny = length(y);

nr = 40;
sou = [60 50 0];
rec = [];
% rec = [linspace(0,100,nr)', zeros(nr,2)];
rec = [rec;linspace(3,47,nr)', zeros(nr,1) + 22 , zeros(nr,1)];
rec = [rec;zeros(nr,1) + 22 ,linspace(3,47,nr)', zeros(nr,1)];
% rec = [40, 50 , 0];


[X,Y] = ndgrid(x,y);
% sx = 1000;
% sy = 20;
sx = 30;
sy = 100000;
al = 5;
Z0 = -10*exp( -( (X - mean(X(:))).^2/(2*sx*sx) + (Y - mean(Y(:))).^2/(2*sy*sy)));
XYZ0 = [X(:), Y(:), Z0(:)];
Az = [cos(45*pi/180), sin(45*pi/180), 0;-sin(45*pi/180), cos(45*pi/180), 0;0 0 1];
A = [cos(al*pi/180), 0, sin(al*pi/180);0 1 0;-sin(al*pi/180), 0, cos(al*pi/180)];
% A = [1, 0, 0;0, cos(al*pi/180), sin(al*pi/180);0, -sin(al*pi/180), cos(al*pi/180)];
XYZ = (A'*XYZ0')'*A;
Z = reshape(XYZ(:,3), nx, ny);
Z = Z - 30;
Z = Z + sin(.001*X*repmat(3*rand(size(Z,1),1),1,size(Z,2)));

% rec = rec*Az;
% rec(:,1) = rec(:,1) + 50;
% rec(:,2) = rec(:,2) - 20;
sou = mean(rec);
sou = [22 22 0];
mesh(X,Y,Z);hold on
plot3(rec(:,1),rec(:,2),rec(:,3),'^k')
% Z = Z - max(Z(:));
% Z = -30*ones(size(X));
% Z(round(nx/2):end,:)=-25;

%%
horizon = struct('dx',dx,'dy',dy,'nx',nx,'ny',ny,'x0',x0,'y0',y0,'Z',Z,'X',X,'Y',Y);
Model.horizon = horizon;

vp = [2800 3600 4700 5700 5900]';
vp(:,2) = vp(:,1)/1.4;
Model.vp = vp;

Model.Approx.type = 'normalEq';

Model.Approx.n_points = 2;
Model.Approx.order = 2;
Model.Approx.lambda = 1;
Model.Approx.deps_x = 1;
Model.Approx.deps_y = 1;

T = cell(1,1);
R = cell(1,1);
Model.options = optimoptions('fminunc','GradObj','on',...
    'Display','notify','DerivativeCheck','off','Algorithm', 'quasi-newton');

for H = 1:1;
    Model.code = [1:H, (H-1):-1:1];
    Model.type = ones(length(Model.code)+1,1);
    
    [ray, time] = init_model(sou,rec,Model);
    R(H) = {ray};
    T(H) = {time};
end
%%
close all

% plot_result3d(sou,rec,T,R,horizon,Model.type)
plot_result3d_rays(sou,rec,T,R,horizon,Model.type, ax)
