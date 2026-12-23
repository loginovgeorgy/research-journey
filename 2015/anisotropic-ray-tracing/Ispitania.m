clear variables;
close all;
warning off;
addpath(genpath('sub'));

% Model.Velocity=[...
%     1500 1000;...
%     3700 1000;...
%     2700 1000;...
%     3500 1000;...
%     ];

Model.Velocity=[...
    1000 1000;...
    1000 1000;...
    1000 1000;...
    1000 1000;...
    ];

Model.Velocity(:,2) = Model.Velocity(:,1)/1.45;
Model.Bound=[...
%     0 0 1 100;...
    %     0 0 1 200;...
    %     0 0 1 300;...
    ];

% rec1 = [500*ones(1,6);linspace(0,300,6);zeros(1,6)];
% rec2 = [linspace(0,500,6);1600 2000*ones(1,4) 1600;zeros(1,6)];
% rec3 = [250; 1000; 0];
% Model.Source=[0 0 350;];
% Model.Reciever=([rec1, rec2, rec3])';
N=8;
Model.Source=[500 -500 300;];
rec1 = [500*ones(1,N); 500*ones(1,N);linspace(0,300,N)];
rec2 = [-500*ones(1,N); -500*ones(1,N);linspace(0,300,N)];
Model.Reciever=([rec1,rec2])';
% Plot_Model(Model);
%%
Model=F_Rays(Model);

options=optimset('fminunc');
% options=optimset('fminsearch');
options.Display='off';


rng(0,'twister');

Sou0 = randn(1,3);
%         x = lsqnonlin(@M_Inversion,Sou0,[],[],[],Model);
[x,fval]= fminunc(@M_Inversion,Sou0,[],Model);
%     [x,fval] = fmincon(fun,Sou0,A,b,[],[],[],[],[],options,Model);
%     [x,fval]= fminsearch(@M_Inversion,Sou0,[],Model);
XYZ = x;
Plot_Model(Model);
Plot_Rays(Model);
plot3(XYZ(1),XYZ(2),XYZ(3),'ob');
drawnow

% [XX,YY] = meshgrid(linspace(0,2000,20));
% GridFval = zeros(size(XX));
% for jx = 1:size(XX,1)
%     for jy = 1:size(YY,1)
%         GridFval(jy,jx) = M_Inversion([XX(jy,jx) YY(jy,jx) 350],Model);
%     end
% end
% %%
% imagesc(linspace(0,2000,20),linspace(0,2000,20),GridFval);hold on;colormap(gray)
% plot(Model.Reciever(:,1),Model.Reciever(:,2),'^r','markerfacecolor','r');hold on;
