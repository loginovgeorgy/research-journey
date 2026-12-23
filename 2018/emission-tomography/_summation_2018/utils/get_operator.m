function [AGp, AGs] = get_operator(Receivers, Source, varargin)

if nargin > 2
    vp_vs_ratio = varargin{1};
else
    vp_vs_ratio = 1.73;
end

if nargin > 3
    rho = varargin{2};
else
    rho = 2000;
end

if nargin > 4
    dim = varargin{3};
else
    dim = 3;
end

if dim == 3
notation = [...
    1, 6, 5;...
    6, 2, 4;...
    5, 4, 3];
else
    notation = [...
    1, 3;...
    3, 2];
end


nr = size(Receivers,1);
Kp = 4*pi*rho*(vp_vs_ratio)^3;
Ks = 4*pi*rho*(1)^3;

AGp = zeros(nr*3, 6);
AGs = zeros(nr*3, 6);

for jr = 1:nr
    n = (Receivers(jr,:) - Source);
    R = norm(n);
    n = n/R;
    for i = 1:dim
        jc = (jr-1)*dim+i;
        for k = 1:dim
            for l = 1:dim
                jd = notation(k, l);
                gp = n(i)*n(k)*n(l)/(Kp*R);
                gs = -(n(i)*n(k)-(i==k))*n(l)/(Ks*R);
                AGp(jc, jd) = AGp(jc, jd) + gp;
                AGs(jc, jd) = AGs(jc, jd) + gs;
            end
        end
    end
end

end
