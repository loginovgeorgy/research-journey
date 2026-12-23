function m = build_clvd_moment(vec)

l = vec(1);
d = vec(2);
p = vec(3);

Ax = @(x) [1 0 0;
    0 cos(x*pi/180) -sin(x*pi/180);
    0 sin(x*pi/180) cos(x*pi/180)];

Ay = @(x) [cos(x*pi/180) 0 sin(x*pi/180);
    0 1 0;
    -sin(x*pi/180) 0 cos(x*pi/180)];

Az = @(x) [cos(x*pi/180) -sin(x*pi/180) 0;
    sin(x*pi/180) cos(x*pi/180) 0;
    0 0 1];


E = [-2 0 0;0 1 0;0 0 1];
Ar = Az(l)*Ax(d)*Ay(p);
E = Ar'*E*Ar;

m = [E(1,1),E(2,2),E(3,3),E(2,3),E(1,3),E(1,2)];
m(abs(m)<4*eps) = 0;