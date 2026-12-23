function [Time,G]=M_Ferma_ANI(x0,ABCD,Sou,Rec,Model)
XYZ=[Sou;x0 F_FlatS(x0,ABCD);Rec];

% l=sqrt(sum((XYZ(2:end,:)-XYZ(1:end-1,:)).^2,2));
R=XYZ(2:end,:)-XYZ(1:end-1,:);
V=zeros(size(R,1),1);
alfa=zeros(size(R,1),1);
betta=zeros(size(R,1),1);
phi=zeros(size(R,1),1);
thet=zeros(size(R,1),1);
for k=1:size(R,1)
    [V(k),alfa(k),betta(k),phi(k),thet(k)]=F_GetVelRay(R(k,:),Model(k),1,1);
end
n=[sin(betta).*cos(alfa), sin(betta).*sin(alfa), cos(betta)];
l=[sin(thet).*cos(phi), sin(thet).*sin(phi), cos(thet)];
dldt=[cos(thet).*cos(phi), cos(thet).*sin(phi), -sin(thet)];
dldp=[-sin(thet).*sin(phi), sin(thet).*cos(phi), zeros(size(phi))];

L=sqrt(sum((R).^2,2));

dvdx=zeros(size(R,1),3);
for k=1:size(R,1)
    dvdt=-V(k)*((n(k,:)*dldt(k,:)')/(n(k,:)*l(k,:)'));
    dvdp=-V(k)*((n(k,:)*dldp(k,:)')/(n(k,:)*l(k,:)'));
   for i=1:3
       dtdx=(l(k,3)*L(k)-(i==3))/(L(k)*sin(thet(k)));
       dpdx=(l(k,1)*(i==2)-l(k,2)*(i==1))/(L(k)*sin(thet(k))*sin(thet(k)));
       dvdx(k,i)=dvdt.*dtdx+dvdp.*dpdx;
   end
end

XYZ=[Sou;x0 F_FlatS(x0,ABCD);Rec];
l=circshift(XYZ,-1)-XYZ;
l=sqrt(sum(l.^2,2));
Time=sum(l(1:(end-1))./V);


dV1=dvdx(1:end-1,:);
dV2=dvdx(2:end,:);
if nargout > 1
    dl1=XYZ(2:end-1,:)-XYZ(1:end-2,:);
    dl2=XYZ(3:end,:)-XYZ(2:end-1,:);
    L1=sqrt(sum(dl1.^2,2));
    L2=sqrt(sum(dl2.^2,2));
    V1=V(1:end-1);
    V2=V(2:end);
    
    qx=(ABCD(:,1)./ABCD(:,3));
    qy=(ABCD(:,2)./ABCD(:,3));
%     G=[ ((dl1(:,1)+qx.*dl1(:,3))./V1.*L1)-L1.*(dV1(:,1)./(V1.^2))-...
%         ((dl2(:,1)+qx.*dl2(:,3))./V2.*L2)+L2.*(dV2(:,1)./(V2.^2)),...
%         ((dl1(:,2)+qy.*dl1(:,3))./V1.*L1)-L1.*(dV1(:,2)./(V1.^2))-...
%         ((dl2(:,2)+qy.*dl2(:,3))./V2.*L2)+L2.*(dV2(:,2)./(V2.^2))];
    G=[ ((dl1(:,1)+qx.*dl1(:,3))./V1.*L1)-...
        ((dl2(:,1)+qx.*dl2(:,3))./V2.*L2),...
        ((dl1(:,2)+qy.*dl1(:,3))./V1.*L1)-...
        ((dl2(:,2)+qy.*dl2(:,3))./V2.*L2)];

end


end