close all;clear variables;
V=[2;4];
Rec=[2 0 2];
Sou=[0 0 0];
ABCD=[.2 0 1 1];
ZZ=@(x,y,C) (C(1)*x+C(2)*y+C(4))*(1/C(3));
TIME=@(XYZ,V) sum(sqrt(sum((XYZ(2:end,:)-XYZ(1:end-1,:)).^2,2))./V);


plot(Sou(1),Sou(3),'pr');hold on;
plot(Rec(1),Rec(3),'^k');
plot([0 3],ZZ([0 3],[0 0],ABCD));

dx=[1e-2, 1e-3, 1e-4, 1e-5, 1e-6, 1e-7, 1e-8, 1e-9, 1e-10];
N=length(dx);
temp1=zeros(N,3);
XYZ=[Sou;1 0 ZZ(1,0,ABCD);Rec];
time0=TIME(XYZ,V);

XYr=[2 2];
XYs=[0 0];
AB=ABCD([1,4]);
for k=1:N;
    x=1+dx(k);
    XYZ=[Sou;(1+dx(k)) 0 ZZ(x,0,ABCD);Rec];
    
    temp1(k,1)=F_Derives([x 0],ABCD,Sou,Rec,V);
    temp1(k,2)=F_derive2D(x,XYs,XYr,AB,V);
    temp1(k,3)=(TIME(XYZ,V)-time0)/dx(k);
%     temp1(k,3)=(TIME(XYZ,V));
end

% close all;clear all;
% V=[2;4];
% XYr=[2 2];
% XYs=[0 0];
% AB=[.1 1];
% YY=@(x,AB) (AB(1)*x+AB(2));
% TIME=@(XY,V) sum(sqrt(sum((XY(2:end,:)-XY(1:end-1,:)).^2,2))./V);
% 
% dx=[1e-2, 1e-3, 1e-4, 1e-5, 1e-6, 1e-7, 1e-8, 1e-9, 1e-10];
% N=length(dx);
% temp1=zeros(N,3);
% 
% XY=[XYs;[1 YY(1,AB)];XYr];
% time0=TIME(XY,V);
% plot([0 3],YY([0 3],AB));hold on;
% for k=1:N;
%     x=1+dx(k);
%     XY1=[XYs;[x YY(x,AB)];XYr];
%     temp1(k,2)=F_derive2D(x,XYs,XYr,AB,V);
%     temp1(k,3)=(TIME(XY1,V)-time0)/dx(k);
%     %     temp1(k,3)=(TIME(XY1,V));
%     plot(XY1(:,1),XY1(:,2),'^-k');hold on;
% end