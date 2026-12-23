function [time,ray,dray] = F_RayTime_2D(Sou,Rec,V,x0,Bound,options)

[Xs,time] = fminunc(@TimeAlongRay,x0,options,Bound,Sou,Rec,V);
ray = [Sou;Xs F_FlatLine(Xs,Bound);Rec];
[~,dray] = TimeAlongRay(Xs,Bound,Sou,Rec,V);

    function [Time,G] = TimeAlongRay(x0,Bound,Sou,Rec,V)
        XYZ = [Sou;x0 F_FlatLine(x0,Bound);Rec];
        l = circshift(XYZ,-1)-XYZ;
        l = sqrt(sum(l.^2,2));
        Time = sum(l(1:(end-1))./V);
        
        if nargout > 1
            dl1 = XYZ(2:end-1,:)-XYZ(1:end-2,:);
            dl2 = XYZ(3:end,:)-XYZ(2:end-1,:);
            VL1 = sqrt(sum(dl1.^2,2)).*V(1:end-1);
            VL2 = sqrt(sum(dl2.^2,2)).*V(2:end);
            
            qx = (Bound(:,1)./Bound(:,2));
            G = ((dl1(:,1)+qx.*dl1(:,2))./VL1)-((dl2(:,1)+qx.*dl2(:,2))./VL2);
        end
        
    end
end