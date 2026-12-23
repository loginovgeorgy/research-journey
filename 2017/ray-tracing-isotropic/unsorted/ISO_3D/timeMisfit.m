function resnorm = timeMisfit(x0)

global ModelSyn TimeObs
ModelSyn.Source = x0;
ModelSyn = F_RT_ISO_3D(ModelSyn);

resnorm = sum((ModelSyn.Time(:) - TimeObs(:)).^2);
end