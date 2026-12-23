function [UXYp,UXYs] = F_ISO_AMG_CZ(Source,Receiver,M0)


rho = 2000;
Velocity = [1 1.7];
nRec = size(Receiver,1);
Dim = size(Receiver,2);

Kp = 4*pi*rho*(Velocity(1)^3);
Ks = 4*pi*rho*(Velocity(2)^3);

UXYp = zeros(nRec, Dim);
UXYs = zeros(nRec, Dim);

for jr = 1:nRec

    n = (Receiver(jr, :)-Source);
    R = norm(n);
    n = n/R;

    for i = 1:Dim
        for k = 1:Dim
            for l = 1:Dim

                UXYp(jr, i) = UXYp(jr, i) + M0(k, l)*n(i)*n(k)*n(l)/(Kp*R);
                UXYs(jr, i) = UXYs(jr, i) - M0(k, l)*(n(i)*n(k)-(i==k))*n(l)/(Ks*R);

            end

        end
        
    end
end

end
