% function [Source,tau,misfit,TimeSyn] = F_INV_3D_ISO(Model)
function [Source,misfit] = F_INV_3D_ISO(Model)
% options = optimoptions('fminunc','GradObj','on',...
%         'Display','off','DerivativeCheck','on',...
%         'Algorithm', 'quasi-newton');
%     func = @(Sou0,options,TimeObs,Model) fminunc(@F_Residual,Sou0,options,TimeObs,Model);

% options = optimset('LargeScale', 'on', 'Display','off', 'DerivativeCheck', 'off', ...
%     'Jacobian','on', 'ScaleProblem', 'obj-and-constr', ...
%     'MaxIter',100, 'MaxFunEvals', 200);

TimeObs = Model.Time(:);
% func = @(Sou0,options,TimeObs,Model) lsqnonlin(@F_Residual,Sou0,[],[],options,TimeObs,Model);
% func = @(Sou0,options,TimeObs,Model) lsqcurvefit(@F2_RT_ISO_3D,Sou0,Model,TimeObs,[],[]);   % Invoke optimizer

a = -10;
    b = 10;
Sou0 = (b-a).*rand(1,3) + a;
% [Source,misfit] = func(Sou0,options,TimeObs,Model);
% [Source,misfit] = lsqcurvefit(@F2_RT_ISO_3D,Sou0,Model,TimeObs);   % Invoke optimizer
[Source,misfit] = lsqnonlin(@F_Residual,Sou0,[],[],[],TimeObs,Model);   % Invoke optimizer
end