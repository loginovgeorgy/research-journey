function [UXYp,UXYs,Ap,As,Rp,Rs,UXYp2,UXYs2,m0] = F_ISO_AMG(Model)
M0 = Model.M0;

nRec = size(Model.Receiver,1);
Dim = size(Model.Receiver,2);
rho = 2000;
Kp = 4*pi*rho*(Model.Velocity(1))^3;
Ks = 4*pi*rho*(Model.Velocity(2))^3;

UXYp = zeros(nRec,Dim);
UXYs = zeros(nRec,Dim);
AKp = zeros(nRec*Dim,Dim,Dim);
AKs = zeros(nRec*Dim,Dim,Dim);

for jr = 1:nRec

    n = (Model.Receiver(jr,:)-Model.Source);
    R = norm(n);
    n = n/R;

    if Dim == 2
        R = sqrt(R);
    end
    
    for i = 1:Dim
        
        jc = (jr-1)*Dim+i;

        for k = 1:Dim

            for l = 1:Dim

                UXYp(jr,i) = UXYp(jr,i) + M0(k,l)*n(i)*n(k)*n(l)/(Kp*R);
                UXYs(jr,i) = UXYs(jr,i) - M0(k,l)*(n(i)*n(k)-(i==k))*n(l)/(Ks*R);
                AKp(jc,k,l) = n(i)*n(k)*n(l)/(Kp*R);
                AKs(jc,k,l) = -(n(i)*n(k)-(i==k))*n(l)/(Ks*R);

            end

        end
        
    end
end
Ap = sqrt(sum(UXYp.^2,2));
As = sqrt(sum(UXYs.^2,2));
switch Dim
    case 2
        m0 = [M0(1,1); M0(1,2); M0(2,2)];
        Rp = [squeeze(AKp(:,1,1)) squeeze(AKp(:,1,2))+squeeze(AKp(:,2,1)) squeeze(AKp(:,2,2))];
        Rs = [squeeze(AKs(:,1,1)) squeeze(AKs(:,1,2))+squeeze(AKs(:,2,1)) squeeze(AKs(:,2,2))];
        
        UXYp2 = Rp*m0;
        UXYs2 = Rs*m0;
        
%         UXYp2 = [Rp(1:Dim:end,:)*m0 Rp(Dim:Dim:end,:)*m0];
%         UXYs2 = [Rs(1:Dim:end,:)*m0 Rs(Dim:Dim:end,:)*m0];
        
    case 3
        m0 = [M0(1,1); M0(1,2); M0(1,3); M0(2,3); M0(3,3); M0(2,2)];
        Rp = [AKp(:,1) AKp(:,2)+AKp(:,4) AKp(:,3)+AKp(:,7) AKp(:,5) AKp(:,6)+AKp(:,8) AKp(:,9)];
        Rs = [AKs(:,1) AKs(:,2)+AKs(:,4) AKs(:,3)+AKs(:,7) AKs(:,5) AKs(:,6)+AKs(:,8) AKs(:,9)];
        
        UXYp2 = [Rp(1:Dim:end,:)*m0 Rp(2:Dim:end,:)*m0 Rp(Dim:Dim:end,:)*m0];
        UXYs2 = [Rs(1:Dim:end,:)*m0 Rp(2:Dim:end,:)*m0 Rs(Dim:Dim:end,:)*m0];
end


end
