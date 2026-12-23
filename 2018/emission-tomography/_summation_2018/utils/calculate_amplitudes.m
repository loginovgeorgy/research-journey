function [UXYp,UXYs] = calculate_amplitudes(Source,Receiver,m)

m = moment_convert(m);

nRec = size(Receiver,1);
Dim = size(Receiver,2);

switch length(m(:))
    case 6
        m = moment_convert(m);
    case 9
        m = m;
    otherwise
        UXYp = nan(nRec,Dim);
        UXYs = nan(nRec,Dim);
        return
end

UXYp = zeros(nRec,Dim);
UXYs = zeros(nRec,Dim);

rho = 2000;
Velocity = [1.7 1];


Kp = 4*pi*rho*(Velocity(1))^3;
Ks = 4*pi*rho*(Velocity(2))^3;



for jr = 1:nRec

    n = (Receiver(jr,:)-Source);
    R = norm(n);
    n = n/R;

    for i = 1:Dim
        for k = 1:Dim
            for l = 1:Dim

                UXYp(jr,i) = UXYp(jr,i) + m(k,l)*n(i)*n(k)*n(l)/(Kp*R);
                UXYs(jr,i) = UXYs(jr,i) - m(k,l)*(n(i)*n(k)-(i==k))*n(l)/(Ks*R);

            end

        end
        
    end
end

end
