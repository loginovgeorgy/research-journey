% M. L. Jost and R. B. Herrmann
% A Student's Guide to and Review of Moment Tensors
% Seismological Research Letters, Volume 60, No. 2, Apnl _ June, 1999
%  strike, p, dip, d, and slip, l,
function m = build_dc_moment(vec)

l = vec(1);
d = vec(2);
p = vec(3);

Mxx = -(sin(d)*cos(l)*sin(2*p) + sin(2*d)*sin(l)*(sin(p).^2));
Myy = (sin(d)*cos(l)*sin(2*p) - sin(2*d)*sin(l)*(cos(p).^2));
Mzz = sin(2*d)*sin(l);
Mxy = (sin(d)*cos(l)*cos(2*p) + .5*sin(2*d)*sin(l)*sin(2*p));
Mxz = -(cos(d)*cos(l)*cos(p) + cos(2*d)*sin(l)*sin(p));
Myz = -(cos(d)*cos(l)*sin(p) - cos(2*d)*sin(l)*cos(p));

% M = [Mxx, Mxy, Mxz;...
%     Mxy, Myy, Myz;...
%     Mxz, Myz, Mzz];
m = [Mxx,Myy,Mzz,Myz,Mxz,Mxy];
m(abs(m)<4*eps) = 0;