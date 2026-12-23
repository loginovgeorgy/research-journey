function Model=parF_Rays(Model,MType,options)
if nargin<2 || ~ischar(MType)
    MType='ISO';
end

if nargin<3 
    options = optimoptions('fminunc','GradObj','on',...
        'Display','off','DerivativeCheck','off');
end

N_Interf=size(Model.Bound,1);

if N_Interf~=0
    InitialRay = ['[YX0, Interf_OUT, I_Layer, TTime_Method] ='...
        'C_InitRay0(Sou,Rec,Model.Bound);'];
else
    InitialRay = [...
        'I_Layer=1;'...
        'TTime_Method = [''time=sqrt(sum((Sou-Rec).^2))/Velocity;XYZs=[];''];'];
end
    
if strcmp(MType,'ISO')
    OptMethod = 'M_Ferma';
    NWaves=2;
elseif strcmp(MType,'ANI')
    OptMethod = 'M_Ferma_ANI';
    NWaves=3;
end

B=repmat(Model.Reciever,1,1,size(Model.Source,1));
% C=permute(repmat(Model.Source,1,1,size(Model.Reciever,1)),[3 2 1]);
C=repmat(Model.Source,1,1,size(Model.Reciever,1));

RecAr=reshape((permute(B,[1 3 2])),[],3);
SouAr=reshape((permute(C,[1 3 2])),[],3);


[tmp] = C_dec2ang(RecAr-SouAr);
Model.Azimuth = tmp(:,1); 
Model.Polar = tmp(:,2); 
Model.Distance = tmp(:,3); 

NRays=size(RecAr,1);


Model.Time=nan(NRays,NWaves);
Model.Vgr=nan(NRays,NWaves);
Model.Ray=cell(NRays,NWaves);
Model.Ray4Frechet=nan(NRays,4*NWaves);
Model.SouAr = SouAr;


ArTime=nan(NRays,NWaves);
ArVelocity = Model.Velocity;
for ir=1:NRays % loop over rays
    disp(['rec ' num2str(ir) ' from ' num2str(NRays)])
    Rec=RecAr(ir,:);
    Sou=SouAr(ir,:);
    
    if N_Interf~=0
        [YX0, Interf_OUT, I_Layer, TTime_Method] = C_InitRay0(Sou,Rec,Model.Bound);
    else
%                  time=sqrt(sum((Sou-Rec).^2))/Velocity;XYZs=[];
    end
    
    for i_Wave=1:NWaves
        Velocity=ArVelocity(I_Layer,i_Wave);
        
        if N_Interf~=0
            [YX0, Interf_OUT, I_Layer, TTime_Method] = C_InitRay0(Sou,Rec,Model.Bound);
        else
            %                  time=sqrt(sum((Sou-Rec).^2))/Velocity;XYZs=[];
        end
        Ray=[Sou;XYZs;Rec];
               
%         Model.Time(ir,i_Wave)=time;
ArTime(ir,i_Wave)=time;
%         Model.Ray(ir,i_Wave)={Ray};
%         Model.Ray4Frechet(ir,((i_Wave-1)*4+1):4*i_Wave)=[Ray(2,:)-Ray(1,:) Velocity(1)];
        
%         tmp=circshift(Ray,-1)-Ray;
%         Model.Distance=sqrt(sum(tmp(end-1).^2,2));
    end
end
Model.Time = ArTime;
end