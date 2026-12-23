clear variables;close all;

load('Results_test3.mat')

E1 = zeros(length(Results),1);
E2 = zeros(length(Results),1);
for k = 1:length(Results)
    x0 =  Results(k).x0;
    xinv =  Results(k).xstart;
    dx = xinv - repmat(x0,size(xinv,1),1);
    dx = dx(:,2:end);
    E1(k) = mean(dx(:));
    E2(k) = std(dx(:));
end

load('Coord.mat');
r0 = 200;
Ns = 5; %sqrt(Ns)
XYZ = mean(Rec);
v1 = mean(Rec(1:8,:)) - mean(Rec(9:end,:));
azimuth = cart2sph(v1(1),v1(2),v1(3));

[x,y] = meshgrid(linspace(-r0,r0,Ns));
Sou = [zeros(Ns*Ns,1) x(:),y(:)];


X = reshape(Sou(:,1),Ns,Ns);
Y = reshape(Sou(:,2),Ns,Ns);
Z = reshape(Sou(:,3),Ns,Ns);
C = reshape(E2,Ns,Ns);

surf(X,Y,Z,C)



