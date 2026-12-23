function f=F_derive2D(x,XYs,XYr,AB,V)

a=AB(1);b=AB(2);
xs=XYs(1);zs=XYs(2);
xr=XYr(1);zr=XYr(2);
v1=V(1);v2=V(2);
l1=sqrt(sum((x-xs)^2+(a*x+b-zs)^2));
l2=sqrt(sum((x-xr)^2+(a*x+b-zr)^2));
z=a*x+b;
f=(((x-xs)+a*(z-zs))/(l1*v1))-(((xr-x)+a*(zr-z))/(l2*v2));
end
     
     
%      StringForm   FortranForm