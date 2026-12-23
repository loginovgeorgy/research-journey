function f = F_INV_2D_ISO(Sou,TimeObs,Model)
Model.Source = Sou;
Model = F_RT_ISO_2D(Model);
TimeSyn = Model.Time;

f = sum((TimeObs - TimeSyn).^2);
end