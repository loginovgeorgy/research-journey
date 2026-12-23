clear variables;
close all;
nx1 = 12;
nx3 = 4;
tmp = load('Rec3.mat');
RecV = tmp.Rec';

v1 = RecV(nx1,1:2) - RecV(1,1:2);
v3 = RecV((nx3-1)*nx1+1,1:2) - RecV(1,1:2);

v1 = reshape(v1,1,[]);v3 = reshape(v3,1,[]);
r1 = norm(v1);r3 = norm(v3);

AV = [v1/norm(v1) 0;v3/norm(v3) 0;0 0  1;];
AX = (AV^(-1));

x1 = AX(:,1)/norm(AX(:,1));
x3 = AX(:,2)/norm(AX(:,2));

RecX = RecV*AX;
RecV2 = RecX*AV;

r1 = 1;r3 = 1;
quiver(RecV(1,1),RecV(1,2),r1*x1(1),r1*x1(2),'color','r');hold on;
quiver(RecV(1,1),RecV(1,2),r3*x3(1),r3*x3(2),'color','r');hold on;

quiver(RecV(1,1),RecV(1,2),r1*v1(1),r1*v1(2),'color','b');hold on;
quiver(RecV(1,1),RecV(1,2),r3*v3(1),r3*v3(2),'color','b');hold on;

plot(RecX(:,1),RecX(:,2),'^r');hold on;
plot(RecV(:,1),RecV(:,2),'^b');hold on;
plot(RecV2(:,1),RecV2(:,2),'^g');hold on;

dv1 = RecV(2,1) - RecV(1,1);
dv3 = RecV(nx1+1,2) - RecV(1,2);

dx1 = RecX(2,1) - RecX(1,1);
dx3 = RecX(nx1+1,2) - RecX(1,2);

fprintf(' dv1 = %g \n dx1 = %g \n dv3 = %g \n dx3 = %g \n', dv1, dx1, dv3, dx3);

figure;
tmp = load('Rec.mat');
RecX = [];
for patch=1:40
RecV = tmp.Rec(:,(patch-1)*nx1*nx3+1:(patch)*nx1*nx3)';

r1 = mean(RecV(:,1));r3 = mean(RecV(:,2));
RecV(:,1) = RecV(:,1) - r1;
RecV(:,2) = RecV(:,2) - r3;
v1 = RecV(nx1,1:2) - RecV(1,1:2);
v3 = RecV((nx3-1)*nx1+1,1:2) - RecV(1,1:2);

v1 = reshape(v1,1,[]);v3 = reshape(v3,1,[]);


AV = [v1/norm(v1) 0;v3/norm(v3) 0;0 0  1;];
AX = (AV^(-1));

x1 = AX(:,1)/norm(AX(:,1));
x3 = AX(:,2)/norm(AX(:,2));

tmp2 = RecV*AX;
tmp2(:,1) = tmp2(:,1) + r1;
tmp2(:,2) = tmp2(:,2) + r3;
RecX = [RecX; tmp2;];

end
tmp.Rec = tmp.Rec';
plot(tmp.Rec(:,1),tmp.Rec(:,2),'^k');hold on;
plot(RecX(:,1),RecX(:,2),'^r');hold on;