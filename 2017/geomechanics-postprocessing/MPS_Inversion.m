function temp = MPS_Inversion(x0,Model,dobs)

switch length(x0)
    case 5
        Model.Velocity = [x0(4) x0(5)];
    case 4
        Model.Velocity = [Model.Velocity(1) x0(4)];
end
% Model.Velocity = [Model.Velocity(1) x0(4)];
Model.M0 = [x0(1),x0(2);x0(2),x0(3)];

[UXYp,UXYs] = F_ISO_AMG(Model);

D = [UXYp;UXYs]; % calculated data
D = Model.K*D./max(abs(D(:)));

temp = sum((dobs - D).^2);
end