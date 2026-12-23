function [f,G] = F_Residual(Sou,TimeObs,Model)
% tau0 = Sou(4);
tau0 = 0;
% Model.Source = [0 0 Sou(1)];
% disp (Sou)
% Model.Source = [Sou(1:2) 1500];
Model.Source = Sou(1:3);
Model = F_RT_ISO_3D(Model);
TimeTmp = Model.Time + tau0;
f = (TimeObs(:) - TimeTmp(:));
if nargout > 1
        ray = [Model.drdx(:).*(f) Model.drdy(:).*(f) Model.drdz(:).*(f)];
%         ray = [Model.drdx(:).*(f) Model.drdy(:).*(f)];
%     ray = Model.drdz(:).*(f);
    G = sum((ray),1);
end
f = sum(f(:).^2);
end