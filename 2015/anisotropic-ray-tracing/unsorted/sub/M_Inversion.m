function [F,G]=M_Inversion(Sou0,ModelObs)
% Az = sum(ModelObs.Azimuth.*ModelObs.AzimuthStd)/sum(ModelObs.AzimuthStd);
% ModelObs.Source =[Sou0(1)*cos(Az) Sou0(1)*sin(Az) Sou0(2)];

ModelObs.Source = Sou0;
ModelSyn=F_Rays(ModelObs);
TimeObs=reshape(ModelObs.Time,1,[]);
TimeSyn=reshape(ModelSyn.Time,1,[]);

F=mean((TimeObs-TimeSyn).^2);

if nargout > 1
    G=Frechet(ModelSyn,TimeObs);
end
% disp([F Sou0])
end