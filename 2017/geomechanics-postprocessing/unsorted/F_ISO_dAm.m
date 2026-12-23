% F_RadiationPattern
% Function calculates the radiation pattern for a given "Model" with fields:
% - single source position ("Source" - [1, Dim])
% - set of receivers ("Reciever" - [nRec, Dim])
% - density ("rho")
% - isotropic velocity ("Velocity" - [1,2] : [Vp, Vs])
%
% The function output is the:
% - model operator "A" for dicplacement: d = Am, m - moment tensor
%
function [d,A] = F_ISO_dAm(Model)

Kp = 4*pi*Model.rho*(Model.Velocity(1))^3;
Ks = 4*pi*Model.rho*(Model.Velocity(2))^3;

nRec = size(Model.Receiver,1);
Dim = size(Model.Receiver,2);


A_tmp = zeros(2*nRec*Dim,Dim*Dim);
for jr=1:nRec
    n = (Model.Receiver(jr,:)-Model.Source);
    R = norm(n);
    n = n/R;
    if Dim == 2
        R = sqrt(R);
    end
    
    for i=1:Dim
        jc = 1;
        
        jrp = (jr-1)*Dim+i;
        jrs = nRec*Dim+(jr-1)*Dim+i;
        for k = 1:Dim
            for l = 1:Dim
                A_tmp(jrp,jc) = n(i)*n(k)*n(l)/(Kp*R);
                A_tmp(jrs,jc) = -(n(i)*n(k)-(i==k))*n(l)/(Ks*R);
                jc = jc + 1;
            end
        end
    end
end


if Dim == 2
    A = [A_tmp(:,1) A_tmp(:,2)+A_tmp(:,3) A_tmp(:,4)];
else
    A = [A_tmp(:,1) A_tmp(:,2)+A_tmp(:,4) A_tmp(:,3)+A_tmp(:,7) A_tmp(:,5) A_tmp(:,6)+A_tmp(:,8) A_tmp(:,9)];
end

if isfield(Model,'mt')
    d = A*Model.mt;
else
    d = [];
end
end %F_ModelOperator