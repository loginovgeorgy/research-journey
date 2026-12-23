function [YX0,Interf_OUT,I_Layer,TTime_Method]=C_InitRay0(Sou,Rec,Interf_IN)

Interf_IN=sortrows(Interf_IN,4);
A=Interf_IN(:,1)';
B=Interf_IN(:,2)';
C=Interf_IN(:,3)';
D=Interf_IN(:,4)';

N_Interf = size(Interf_IN,1);
Layers = (1:(N_Interf+1))';
A_Interf = (1:N_Interf)';

x1=repmat(Sou(1),1,N_Interf);
y1=repmat(Sou(2),1,N_Interf);
z1=repmat(Sou(3),1,N_Interf);

a=repmat((Rec(1)-Sou(1)),1,N_Interf);
b=repmat((Rec(2)-Sou(2)),1,N_Interf);
c=repmat((Rec(3)-Sou(3)),1,N_Interf);

t=(D-A.*x1-B.*y1-C.*z1)./(a.*A+b.*B+c.*C);
x=x1+t.*a;
y=y1+t.*b;

Ztmp=[[-inf;F_FlatS(Sou,Interf_IN)],[F_FlatS(Sou,Interf_IN); inf]];
SouInd=find(Sou(3)>Ztmp(:,1) & Sou(3)<=Ztmp(:,2));
tmp=sortrows([A_Interf t'],2);
I_Interf=tmp(tmp(:,2)>0 & tmp(:,2)<=1,1);

t=[t(1:SouInd-1)';eps;t(SouInd:end)'];
x=[x(1:SouInd-1)';Sou(1);x(SouInd:end)'];
y=[y(1:SouInd-1)';Sou(2);y(SouInd:end)'];

Index=logical((t>0 & t<=1));
IND=(sortrows([Layers(Index) x(Index) y(Index) t(Index)],4));


Interf_OUT = Interf_IN(I_Interf,:);
I_Layer = IND(:,1);
YX0 = IND(2:end,2:3);

if (length(I_Layer)==1)
    TTime_Method = [...
        'time=sqrt(sum((Sou-Rec).^2))/Velocity;'...
        'XYZs=[];'];
    
elseif (length(I_Layer)>1)
    TTime_Method = [...
        '[XYs,time]=fminunc(OptMethod,YX0,options,Interf_OUT,Sou,Rec,Velocity);'...
        'XYZs=[XYs F_FlatS(XYs,Interf_OUT)];'];
end

end