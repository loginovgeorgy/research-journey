clear variables;
close all;

Velocity=[3000 1500;...
    2500 1000;...
    3200 1300;...
    2400 1600];

Bound = repmat([0 1],3,1);
Bound(:,3) = [50 120 250]';
Receiver=[zeros(10,1) linspace(0,300,10)'];
% Receiver=[linspace(0,100,10)' zeros(10,1)];
Source=[100 0];

Model = struct('Velocity',Velocity,'Bound',Bound,'Source',Source,'Receiver',Receiver,'Ray',[]);


Model = F_RT_ISO_2D(Model);

A_PlotModel(Model)

