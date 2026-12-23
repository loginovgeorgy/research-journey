function [V,alfa,betta,phi,thet]=F_GetVelRay(p,Model,type,wave)
phi=(atan2((p(2)),(p(1))));
thet=atan2(norm(p(1:2)),p(3));
switch type
    case 1
        A1=Model.phi-phi;
        A2=Model.thetta-thet;
        A3=abs(A1)+abs(A2);
        [I,J]=ind2sub(size(A3),find(A3==min(A3(:))));
        V=Model.Velray(I,J);
        [I,J]=ind2sub(size(V),find(V==max(V(:))));
        alfa=Model.alfa(I);
        betta=Model.betta(J);
        V=max(V(:));
    case 0
        [~,Vertices,Objects]=isocontour(Model.phi(:,:,wave),phi);
        [~,Vertices2,Objects2]=isocontour(Model.thetta(:,:,wave),thet);
        N=size(Objects2,2);
        if size(Objects2,2)>3
            N=3;
        end
        V=zeros(N,1);
        alfa=zeros(N,1);
        betta=zeros(N,1);
        for k=1:N
            [x,y]=(polyxpoly(Vertices(Objects{1},2),Vertices(Objects{1},1),...
                Vertices2(Objects2{k},2),Vertices2(Objects2{k},1)));
            if isempty(x) || isempty(y)
                disp([phi thet]*180/pi)
            end
            %             plot(Vertices(Objects{1},2),Vertices(Objects{1},1));hold on;plot(Vertices2(Objects2{k},2),Vertices2(Objects2{k},1));
            x=round(x);y=round(y);
            V(k)=Model.Velray(int16(y(1)),int16(x(1)),wave);
            alfa(k)=Model.alfa(int16(y(1)));
            betta(k)=Model.betta(int16(x(1)));
        end
        
end
end