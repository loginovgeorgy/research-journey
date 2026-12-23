clear all;close all;

Dep=-.3;
NumR=6;
Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
Reciever=[Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
Reciever=[Reciever;repmat([.25 1 0],10,1)];
% Reciever=[Reciever;.15 1.2 .5];
% Reciever=[Reciever;.15 .8 .5];
% Reciever=[Reciever;.25 .8 .5];
% Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
% Reciever=[Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
% Reciever=[Reciever;.25 1 0];


rng(0,'twister');
% Tnoise=.0015;
Tnoise=.00;

NSy=50;
NSz=50;
NSx=50;
z=linspace(-.4,.2,NSz);
x=linspace(-.5,1,NSx);
y=linspace(0,1.99,NSy);

% z=linspace(-.1,.1,NSz)-0;
% x=linspace(-.1,.1,NSx);
% y=linspace(-.1,.1,NSy);

% NSz2=5;
% Reciever=[zeros(NSz2,1)-.1 zeros(NSz2,1)-.1 linspace(-.1,.1,NSz2)'];
% Reciever=[Reciever;zeros(NSz2,1)+.1 zeros(NSz2,1)+.1 linspace(-.1,.1,NSz2)'];
% Reciever=[Reciever;zeros(NSz2,1)+.1 zeros(NSz2,1)-.1 linspace(-.1,.1,NSz2)'];
% Reciever=[Reciever;zeros(NSz2,1)-.1 zeros(NSz2,1)+.1 linspace(-.1,.1,NSz2)'];

[XX,YY,ZZ]=meshgrid(x,y,z);

Func2D=zeros(NSx,NSy);
Func3D=zeros(NSx,NSy);

iZ=7;
Sou=[0.01 1 -.3];
% Sou=[0.34 .21 -.3];
TimeObs =F_Rays_Properties_ISO(Reciever,Sou);
TimeObs = TimeObs+Tnoise.*randn(size(TimeObs));
for xi=1:NSx
    for xj=1:NSy
        for xk=1:NSz
            Func3D(xi,xj,xk)=M_Inversion_ISO([XX(xi,xj,xk),YY(xi,xj,xk),ZZ(xi,xj,xk)],...
            Reciever,TimeObs);
        end
        Func2D(xi,xj)=M_Inversion_ISO([XX(xi,xj,iZ),YY(xi,xj,iZ),ZZ(xi,xj,iZ)],...
            Reciever,TimeObs);
    end
end
% Func3D=Func3D/size(Reciever,1);
% Func2D=Func2D/size(Reciever,1);
plot3(Reciever(:,1),Reciever(:,2),Reciever(:,3),...
    '^k','markerfacecolor','k','markersize',15);hold on;
plot3(Sou(1),Sou(2),Sou(3),'or');

p = patch(isosurface(XX,YY,ZZ,Func3D,.2));
isonormals(XX,YY,ZZ,Func3D,p);
p.FaceColor = 'red';
p.EdgeColor = 'none';
daspect([1,1,1])
view(3); axis tight
camlight 
lighting gouraud
surf(XX(:,:,iZ),YY(:,:,iZ),(Func2D),'edgecolor','none');hold on;
% contour3(S.Model.SX,S.Model.SY,Func2D,200);

% Ac=gray;
colormap(gca,redblue(1000));
axis square tight;
grid on;
% set(gcf,'color',[1 1 1]);
% xlabel('X, км')
% ylabel('Y, км')
% zlabel('Z, км')
% 
% view(0,90)
% h = colorbar;
% ylabel(h, 'Невязка, мс')
% set(gca,'fontsize',10)

