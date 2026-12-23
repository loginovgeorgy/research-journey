clear variables;close all;

dx = 10;
dy = 5;
x0 = 1;
y0 = -50;
 
x = x0:dx:2000;
y = y0:dx:50;

nx = length(x);
ny = length(y);

nr = 50;
sou = [1000 0 0];
rec = [linspace(0,2000,nr)', zeros(nr,2)];

[X,Y] = ndgrid(x,y);

fz1 = @(X,Y) -1000+150*sin(pi/2+0.003*X); 
fz2 = @(X,Y) 70+ 2.*sin(0.15.*X)+0*sin(0.1.*Y); 
fz3 = @(X,Y) 90+ 2.*sin(0.15.*X)+0*sin(0.1.*Y); 

for h = 1:3
    fz = ['fz' num2str(h)];
    Z = eval(['fz' num2str(h) '(X,Y);']);
%     F = scatteredInterpolant(X(:),Y(:),Z(:),'linear');
    horizon = struct('fz',fz,'dx',dx,'dy',dy,'nx',nx,'ny',ny,'x0',x0,'y0',y0,'Z',Z(:));
    Model.horizon(h) = horizon;
end
vp = [1000 2000 3000 4000];
Model.vp = vp;

Model.Approx.type = 'normalEq';

Model.Approx.n_points = 3;
Model.Approx.order = 3;
Model.Approx.lambda = .5;
Model.Approx.deps_x = 1;
Model.Approx.deps_y = 1;
Model.code = 1;

Model.options = optimoptions('fminunc','GradObj','on',...
        'Display','notify','DerivativeCheck','off','Algorithm', 'quasi-newton');

[ray, time] = init_model(sou,rec,Model);
%%
close all
subplot(211)
plot(rec(:,1),time)
subplot(212)
plot3(rec(:,1),rec(:,2),rec(:,3),'^k');hold on;
% mesh(X,Y,Z,'edgecolor','k','facecolor','b');
for k = 1:nr
    curray = ray{k};
    plot3(curray(:,1),curray(:,2),curray(:,3),'k');
end
axis equal;
% set(gca,'zdir','normal','xlim',[-100 100],'ylim',[-10 10])
view(0,0)

for h = 1:1
    fz = ['fz' num2str(h)];
    Z = eval(['fz' num2str(h) '(X,Y);']);
    mesh(X,Y,Z,'edgecolor','k','facecolor','b');
end