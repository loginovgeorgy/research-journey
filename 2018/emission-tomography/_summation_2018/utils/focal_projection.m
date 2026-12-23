function [u, vij1,vij2,vij3] = focal_projection(m)
% m must be voigt-like notation [m11 m22 m33 m23 m13 m12]
% if length(varargin) < 2
%     dx = .02;
% else
%     dx = varargin{1};
% end
dx = .02;
dy = dx;     % grid loop
x = -1:dx:1; y = -1:dy:1;
nx = length(x); ny = length(y); % vectorization of previous code begins here

x2 = repmat(x',1,ny);
y2 = repmat(y,nx,1);
r2 = x2.*x2 + y2.*y2;        
trend = atan2(y2,x2);
plunge = pi/2 - 2*asin(sqrt(r2/2));  % equal area projection
ir = r2 > 1;

% [trend, plunge] = ndgrid(linspace(0, 2*pi, 180));

vij1 = cos(trend).*cos(plunge);   % set up local vector grids
vij2 = sin(trend).*cos(plunge);
vij3 = sin(plunge);

switch length(m(:))
    case 6
    case 9
        m = [m(1,1), m(2,2), m(3,3), m(2,3), m(1,3), m(1,2)];
    otherwise
%         return
        
end
   
u1 = (vij1*m(1) + vij2*m(6) +  vij3*m(5)).*vij1;
u2 = (vij1*m(6) + vij2*m(2) +  vij3*m(4)).*vij2;
u3 = (vij1*m(5) + vij2*m(4) +  vij3*m(3)).*vij3;
u = u1 + u2 + u3;
u(ir) = nan;
end