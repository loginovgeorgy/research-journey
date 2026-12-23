clear variables;
% close all;
warning off;
addpath(genpath('sub'));

Model.Velocity=[...
    2.1 ;...
    2.65;
    2.8;
    3.150;
    3.475;
    3.95;
    4.45;
    5.65;
    6.8;
    7.5;
    8];
Model.Velocity(:,2) = Model.Velocity(:,1)/1.88;
Model.Bound = repmat([0 0 1],10,1);
Model.Bound(:,4) = [.9 1.6 2 2.5 3.2 3.6 6 8 38 40]';

xx = 1.11:10:111;zz = 0.1:10:50;nx = length(xx); nz = length(zz);
[X,Z] = meshgrid(xx,zz);
X = X(:);Z = Z(:);
Model.Reciever=[0 0 0];
Model.Source=([X zeros(size(X)) Z]);
% Model.Source=([0 0 50]);
tic
Model=F_Rays(Model);
toc

TP = Model.Time(:,1);
% TP = reshape(TP,nz,nx);
% imagesc(TP);
