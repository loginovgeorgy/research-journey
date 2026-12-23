clear variables;
close all;

global ModelSyn TimeObs
addpath(genpath('sub'));
% Velocity = [P-wave, S-wave]
Velocity = ...
    [2100 1117;];


load('Coord.mat')
r0 = 200;
Ns = 5; %sqrt(Ns)
XYZ = mean(Rec);
Rec(9:end,2) = Rec(9:end,2) + XYZ(2);
XYZ = mean(Rec);

[y,z] = meshgrid(linspace(-r0,r0,Ns));
Sou = [zeros(Ns*Ns,1) y(:),z(:)];
Ns = size(Sou,1);
Sou = Sou + repmat(XYZ,Ns,1);

% Bound = [A B C D] границы слоев задаются уравнением плоскости
% Ax + By + Cz + D = 0, D - глубина границы
Bound = [];

% Source = [x y z];
Source = Sou;
% Receiver = [x y z];
Receiver = Rec;

Model = struct('Velocity',Velocity,'Bound',Bound,'Receiver',Receiver,'Source',Source);

ModelObs = F_RT_ISO_3D(Model);
A_Plot_Model(ModelObs);
view(90,0)
ModelSyn = ModelObs;

Ninv = 10;
Results = struct('x0',[],'xinv',[],'xstart',[]);
for js = 1:size(Source,1)
    
    Model = struct('Velocity',Velocity,'Bound',Bound,'Receiver',Receiver,'Source',Source(js,:));
    
    ModelObs = F_RT_ISO_3D(Model);

    XStart = [zeros(Ninv,1) 2*r0*rand(Ninv,2) - r0];
    XStart = XStart + repmat(XYZ,Ninv,1);
    
    TimeObs = ModelObs.Time;
    for ji = 1:Ninv
        xstart = XStart(ji,:);
        [xinv,resnorm] = lsqnonlin('timeMisfit',xstart);
        Results(js).xinv(ji,:) = xinv;
        Results(js).xstart(ji,:) = xstart;
        Results(js).resnorm(ji) = resnorm;
        sprintf('source %.f inv %.f',js,ji)
        plot3(xinv(1),xinv(2),xinv(3),'ob');drawnow
    end
    
    Results(js).x0 = Source(js,:);

end

