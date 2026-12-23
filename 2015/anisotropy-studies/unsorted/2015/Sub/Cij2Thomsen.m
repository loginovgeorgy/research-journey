function Ani=Cij2Thomsen(C,ro)

Vp0=sqrt(C(3,3)/ro);
Vs0=sqrt(C(4,4)/ro);
eps=(C(1,1)-C(3,3))/2/C(3,3);
delta=((C(1,3)+C(4,4))^2-(C(3,3)-C(4,4))^2)/2/C(3,3)/(C(3,3)-C(4,4));
gamma=(C(6,6)-C(4,4))/2/C(4,4);
Ani=[Vp0,Vs0,eps,delta,gamma];
end