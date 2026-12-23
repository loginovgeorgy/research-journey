function [AGXp, AGYp, AGXs, AGYs] = get_operator(Receivers, Source, varargin)

if nargin > 2
    vp_vs_ratio = varargin{1};
else
    vp_vs_ratio = 1.73;
end

if nargin > 3
    dim = varargin{2};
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
Kp = (vp_vs_ratio)^3;
Ks = (1)^3;

AGXp = zeros(nr, dim*(dim+1)/2);
AGXs = zeros(nr, dim*(dim+1)/2);

AGYp = zeros(nr, dim*(dim+1)/2);
AGYs = zeros(nr, dim*(dim+1)/2);
for jr = 1:nr
    n = (Receivers(jr,:) - Source);
    R = norm(n);
    %     if dim == 2
    %         R = sqrt(R);
    %     end
    n = n/R;
    
    for k = 1:dim
        for l = 1:dim
            jd = notation(k, l);
            
            AGXp(jr, jd) = AGXp(jr, jd) + n(1)*n(k)*n(l)/(Kp*R);
            AGYp(jr, jd) = AGYp(jr, jd) + n(2)*n(k)*n(l)/(Kp*R);
            AGXs(jr, jd) = AGXs(jr, jd) -(n(1)*n(k)-(1==k))*n(l)/(Ks*R);
            AGYs(jr, jd) = AGYs(jr, jd) -(n(2)*n(k)-(2==k))*n(l)/(Ks*R);
        end
    end
    
end

end
