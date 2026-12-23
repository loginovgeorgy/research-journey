function [Time,G]=M_Ferma(x0,ABCD,Sou,Rec,V)
% x0 = [x0(1) 0 x0(2)];
XYZ=[Sou;x0 F_FlatS(x0,ABCD);Rec];
l=circshift(XYZ,-1)-XYZ;
l=sqrt(sum(l.^2,2));
Time=sum(l(1:(end-1))./V);

if nargout > 1
    dl1=XYZ(2:end-1,:)-XYZ(1:end-2,:);
    dl2=XYZ(3:end,:)-XYZ(2:end-1,:);
    VL1=sqrt(sum(dl1.^2,2)).*V(1:end-1);
    VL2=sqrt(sum(dl2.^2,2)).*V(2:end);
    
    qx=(ABCD(:,1)./ABCD(:,3));
    qy=(ABCD(:,2)./ABCD(:,3));
    G=[((dl1(:,1)+qx.*dl1(:,3))./VL1)-((dl2(:,1)+qx.*dl2(:,3))./VL2),...
        ((dl1(:,2)+qy.*dl1(:,3))./VL1)-((dl2(:,2)+qy.*dl2(:,3))./VL2)];

end
end

% 
% function [Time,G]=M_Ferma(x0,ABCD,Sou,Rec,Model,iwave,key)
% XYZ=[Sou;x0 F_FlatS(x0,ABCD);Rec];
% if strcmp(key,'ISO')
%     Vel=Model(:,iwave);
% end
% 
% Layers=[ABCD(:,5);ABCD(end,6)];
% if strcmp(key,'ISO')
%     p=circshift(XYZ,-1)-XYZ;
%     p=sqrt(sum(p.^2,2));
%     Time=sum(p(1:(end-1))./Vel);
%     if nargout > 1
%         G=F_Derives(x0,ABCD,Sou,Rec,Vel);
%     end
% else
%     Time=0;
%     for i_b=1:size(XYZ,1)-1
%         p=XYZ(i_b+1,:)-XYZ(i_b,:);
%         layer.thetta=Model(Layers(i_b)).thetta(:,:,iwave);
%         layer.phi=Model(Layers(i_b)).phi(:,:,iwave);
%         layer.Velray=Model(Layers(i_b)).Velray(:,:,iwave);
%         V=F_GetVelRay(p,layer,1);
%         Time=Time+norm(p)/V;
%     end
% end
% end