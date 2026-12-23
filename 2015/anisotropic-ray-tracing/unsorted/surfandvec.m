clear variables; close all;

NR=1;
Rec=[1 1 3.5];
Sou=repmat([3 3 1.5],NR,1);

Bound=[...
    0 0 1 0;...
    0 0 1 1;...
    0 0 1 2;...
    0 0 1 3;...
    0 0 1 4;...
    0 0 1 5];

Lays=1:(size(Bound,1)+1);

x10=Sou(:,1);x2=Rec(:,1);
y10=Sou(:,2);y2=Rec(:,2);
z10=Sou(:,3);z2=Rec(:,3);

A0=Bound(:,1);B0=Bound(:,2);
C0=Bound(:,3);D0=Bound(:,4);

a0=((x2-x10));
b0=((y2-y10));
c0=((z2-z10));

x1=repmat(x10,1,size(Bound,1));
y1=repmat(y10,1,size(Bound,1));
z1=repmat(z10,1,size(Bound,1));

a=repmat(a0,1,size(Bound,1));
b=repmat(b0,1,size(Bound,1));
c=repmat(c0,1,size(Bound,1));

A=repmat(A0',size(a,1),1);
B=repmat(B0',size(a,1),1);
C=repmat(C0',size(a,1),1);
D=repmat(D0',size(a,1),1);

t=(D-A.*x1-B.*y1-C.*z1)./(a.*A+b.*B+c.*C);
x=x1+t.*a;
y=y1+t.*b;
z=z1+t.*c;

Ztmp=[[-inf;F_FlatS(Sou,Bound)],[F_FlatS(Sou,Bound); inf]];
SouP=find(Sou(3)>Ztmp(:,1) & Sou(3)<=Ztmp(:,2));
t=[t(1:SouP-1)';eps;t(SouP:end)'];
Index=(t>0 & t<=1);

IND=sortrows([Lays(Index)' t(Index)],2);
disp(IND);

XYZ=[x,y,z];

[Xs,Ys]=meshgrid(-5:.5:5,-5:.5:5);
for k=1:size(Bound,1)
Zs=F_FlatS2(Xs,Ys,Bound(k,:));
surf(Xs,Ys,Zs,'facecolor','none');hold on;

plot3(x(:,k),y(:,k),z(:,k),'og','linewidth',2)

end
plot3(Rec(:,1),Rec(:,2),Rec(:,3),'^k');


for k=1:size(Sou,1)
    plot3([Sou(k,1),Rec(k,1)],[Sou(k,2),Rec(k,2)],[Sou(k,3),Rec(k,3)],'b','linewidth',2)
end

% disp([((x-x1)./a)-((y-y1)./b) ((x-x1)./a)-((z-z1)./c) ((z-z1)./c)-((y-y1)./b)])
% axis([-5 5 -5 5 0 5])
axis equal tight;grid on;
set(gca,'zdir','reverse')