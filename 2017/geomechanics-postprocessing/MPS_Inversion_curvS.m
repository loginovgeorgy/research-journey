function D = MPS_Inversion_curvS(x0,Model)

Model.Velocity = [ Model.Velocity(1) x0(4) ];
% Model.Velocity = [Model.Velocity(1) x0(4)];
Model.M0 = [x0(1),x0(2);x0(2),x0(3)];

[~,UXYs] = F_ISO_AMG(Model);

D = UXYs; % calculated data
D = Model.K*D./max(abs(D(:)));
D = D(:);
end