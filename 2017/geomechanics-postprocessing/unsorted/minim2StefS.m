function temp = minim2StefS(x0,Model,dobs)
nRec = size(Model.Reciever,1);
% Model.Velocity = [x0(4:5)];
Model.mt = x0(1:3);
[dsyn,~] = F_ISO_dAm(Model);
temp = sum((dobs-dsyn(2*nRec+(1:2*nRec))).^2);
end