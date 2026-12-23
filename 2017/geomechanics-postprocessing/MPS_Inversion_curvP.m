function D = MPS_Inversion_curvP(x0,Model)

Model.Velocity = [ x0(4) Model.Velocity(2)];
% Model.Velocity = [Model.Velocity(1) x0(4)];
Model.M0 = [x0(1),x0(2);x0(2),x0(3)];

[UXYp] = F_ISO_AMG(Model);

D = UXYp; % calculated data
D = Model.K*D./max(abs(D(:)));
D = D(:);
end