close all
A3=@(ang) [cos(ang*pi/180) sin(ang*pi/180) 0;...
    -sin(ang*pi/180) cos(ang*pi/180) 0; 0 0 1];
A2=@(ang) [cos(ang*pi/180) 0 sin(ang*pi/180);...
     0 1 0;
    -sin(ang*pi/180) 0 cos(ang*pi/180)];
A1=@(ang) [1 0 0;...
    0 cos(ang*pi/180) sin(ang*pi/180);...
    0 -sin(ang*pi/180) cos(ang*pi/180)];

plot3(...
    [0 0 0 1 1 1 1 1 1 0 0 0 0 0 1 1 0 0]*(1/sqrt(3)),...
    [0 0 0 0 0 0 1 1 1 1 1 1 0 0 0 1 1 0]*(1/sqrt(3)),...
    [0 1 0 0 1 0 0 1 0 0 1 0 0 1 1 1 1 1]*(1/sqrt(3)),'k');hold on;
% phi1=70;theta1=90;theta2=45;
% phi1=phi1*pi/180;theta1=theta1*pi/180;theta2=theta2*pi/180;
% phi2=real(phi1-acos(-cot(theta1)*cot(theta2)));
% 
% q=[sin(theta1)*cos(phi1), sin(theta1)*sin(phi1), cos(theta1)]';
% m=[sin(theta2)*cos(phi2), sin(theta2)*sin(phi2), cos(theta2)]';
% p=cross(q,m);
% B=[m, p, q;];
% B=eye(3,3);
phi=45;
B=A2(45);
B=A3(phi)*B*(A3(phi)');
% B=(A3(phi))*A2(55)*(A3(phi)');
% B=A3(45)*A2(45)*(A3(45)');
% B=(A2(45)')*B*(A2(45));
% B=A2(-45);
% B=2*eye(3,3);
color=[1 0 0;0 1 0;0 0 1;];
plot3([0 1]*(1/sqrt(3)),[0 1]*(1/sqrt(3)),[0 1]*(1/sqrt(3)),'k');
for k=1:3
plot3([0 B(k,1)],[0 B(k,2)],[0 B(k,3)],...
    'color',color(k,:),'linewidth',3)
end
xlabel('x1');ylabel('x2');zlabel('x3')
axis equal;grid on;
% l=1;m=2;
% a=l+2*m;b=l;c=m;
% Cij=[
%     a b b 0 0 0;...
%     b a b 0 0 0;...
%     b b a 0 0 0;...
%     0 0 0 c 0 0;...
%     0 0 0 0 c 0;...
%     0 0 0 0 0 c];
% 
% n=[1 1 1]';
% n=n/norm(n);
%     G = zeros(3, 3);
%     for i=1:3
%         for j=1:3
%             for k=1:3
%                 for l=1:3
%                     p=i*(i==j)+(9-i-j)*(1-(i==j));
%                     q=k*(k==l)+(9-k-l)*(1-(k==l));
%                     G(j,l)=G(j,l)+Cij(p,q)*n(i)*n(k);
%                 end
%             end
%         end
%     end
%             [PolZat,PhVel]=(eigs(G));
%     PolZat=real(PolZat);
%     PhVel=diag(sqrt(real(PhVel)/1));
%     if dot(PolZat(:,1), n) < 0
%         PolZat(:,1)=-PolZat(:,1);
%     end
%     
%     disp(G)