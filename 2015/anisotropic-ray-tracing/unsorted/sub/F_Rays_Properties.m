function Model=F_Rays_Properties(Model)
% F_FlatS(XY(1:2),ABCD);
N_Bound=size(Model.Bound,1);
N_Source=size(Model.Source,1);
N_Reciever=size(Model.Reciever,1);

Layer=[(1:N_Bound)',(2:1+N_Bound)'];
BoundUp=(Model.Bound);BoundDown=flipud(Model.Bound);
LayerUp=Layer;LayerDown=rot90(Layer,2);

VelUp=(Model.Velocity);VelDown=flipud(Model.Velocity);
Model.Ray=cell(N_Source,N_Reciever,3);
if strcmp(Model.key,'ISO')
    Model.Time=zeros(N_Reciever*N_Source,2);
    Q=2;
else
    Model.Time=cell(3,N_Source,N_Reciever,3);
    Model.Front=cell(3,N_Source,N_Reciever,3);
    Q=3;
end
if isnan(Model.Source);
    return;
end
% STORE2=[];
% fileID = fopen('myfile.txt','w');
for i_s=1:N_Source
    Sou=Model.Source(i_s,:);
    %     Zd=F_FlatS([Sou(1)*ones(size(Model.Bound,1)) Sou(2)*ones(size(Model.Bound,1))],Model.Bound);
    %     Zu=[Zd; inf];Zd=[-inf;Zd];
    %     VelS=Model.Velocity(Sou(3)>Zd & Sou(3)<Zu,:);
    for i_r=1:N_Reciever
        Order=[];Vel=[];
        Rec=Model.Reciever(i_r,:);
        if isempty(Model.Bound)
            VelR=Model.Velocity(1,:);
        else
            Zd=[-inf;F_FlatS([Rec(1)*ones(N_Bound) Rec(2)*ones(N_Bound)],Model.Bound)];
            Zu=[Zd(2:end); inf];
            VelR=Model.Velocity(Rec(3)>Zd & Rec(3)<Zu,:);
            for i_b=1:N_Bound
                ABCDu=BoundUp(i_b,:);
                ABCDd=BoundDown(i_b,:);
                if(Rec(3)>Sou(3) &&...
                        Rec(3)>F_FlatS(Rec(1:2),ABCDu) &&...
                        Sou(3)<F_FlatS(Sou(1:2),ABCDu))
                    Order=[Order; ABCDu LayerUp(i_b,:)];
                    Vel=[Vel; VelUp(i_b,:)];
                elseif (Rec(3)<Sou(3) &&...
                        Rec(3)<F_FlatS(Rec(1:2),ABCDd) &&...
                        Sou(3)>F_FlatS(Sou(1:2),ABCDd))
                    Order=[Order; ABCDd LayerDown(i_b,:)];
                    Vel=[Vel; VelDown(i_b,:)];
                end
            end
        end
        Vel=[Vel;VelR];
        
        if ~isempty(Order)
            N=size(Order,1);
            %             L=norm(Rec-Sou)/(N+1);
            for iwave=1:Q
                %                 x0=[Sou(1)*ones(N,1) Sou(2)*ones(N,1)]+[L*(1:N)' L*(1:N)'];
                x0=zeros(N,2);
                if strcmp(Model.key,'ISO')
                    options = optimoptions('fminunc','GradObj','off','Algorithm','trust-region','Display','off');
                    [xn,time]=fminunc('M_Ferma', x0,options, Order,Sou,Rec,Vel,iwave,Model.key);
                    Model.Time((i_s-1)*N_Reciever+i_r,iwave)=(time);
                else
                    [xn,time]=fminunc('M_Ferma', x0,optimset('fminunc'), Order,Sou,Rec,Model.VelModel,iwave,Model.key);
                    Model.Time(iwave,i_s,i_r,1:length(time))={time};
                end
                Model.Ray(i_s,i_r,iwave)={[Sou;xn F_FlatS(xn,Order);Rec]};
                
            end
        else
            for iwave=1:Q
                p=Rec-Sou;
                if strcmp(Model.key,'ISO')
                    time=norm(p)/Vel(:,iwave);
                   Model.Time((i_s-1)*N_Reciever+i_r,iwave)=(time);
                else
                    if isempty(Model.Bound)
                        lay=1;
                    else
                        lay=find((Rec(3)>Zd & Rec(3)<Zu)==1);
                    end
                    layer.thetta=Model.VelModel((lay)).thetta(:,:,iwave);
                    layer.phi=Model.VelModel((lay)).phi(:,:,iwave);
                    layer.Velray=Model.VelModel((lay)).Velray(:,:,iwave);
                    [V,Ang]=F_GetVelRay(p,layer,1);
                    Ang=Ang(:,2);
                    if length(V)>3;V=V(1:3);Ang=Ang(1:3);end
                    if length(V)==1;V(1:3)=V(1);Ang(1:3)=Ang(1);end
                    if length(V)==2;V(3)=V(2);Ang(3)=Ang(2);end
                    time=(norm(p))./V;
                    Model.Time(iwave,i_s,i_r,1:length(time))=num2cell(time);
                    Model.Front(iwave,i_s,i_r,1:length(time))=num2cell(Ang);
                end
                Model.Ray(i_s,i_r,iwave)={[Sou;Rec]};
            end
        end
%         disp(i_r);



% STORE2=[STORE2;Sou Rec Model.Time(1,i_s,i_r) Model.Time(2,i_s,i_r)];
    end
%     fprintf(fileID,'%f   %f  %f   %f   ',[Sou 20]);
% fprintf(fileID,[datestr(now,'yyyy-mm-dd HH:MM:SS') '\r\n']);
% STORE=[ones(20,1) (1:20)' squeeze(Model.Time(1,i_s,:));2*ones(20,1) (1:20)' squeeze(Model.Time(2,i_s,:))];
% fprintf(fileID,'%u   %u   %f\r\n',STORE');
end
% Model.STORE=STORE2;
% fclose(fileID);
end
