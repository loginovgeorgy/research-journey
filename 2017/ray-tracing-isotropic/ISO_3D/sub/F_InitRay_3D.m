function [YX0,Bound_OUT,I_Layer,TimeFunc]=F_InitRay_3D(Sou,Rec,Bound_IN)

Bound_IN = sortrows(Bound_IN,4);
A = Bound_IN(:,1)';
B = Bound_IN(:,2)';
C = Bound_IN(:,3)';
D = Bound_IN(:,4)';

NB = size(Bound_IN,1);
Layers = (1:(NB+1))';
A_Interf = (1:NB)';

x1 = repmat(Sou(1),1,NB);
y1 = repmat(Sou(2),1,NB);
z1 = repmat(Sou(3),1,NB);

a = repmat((Rec(1)-Sou(1)),1,NB);
b = repmat((Rec(2)-Sou(2)),1,NB);
c = repmat((Rec(3)-Sou(3)),1,NB);

t = (D-A.*x1-B.*y1-C.*z1)./(a.*A+b.*B+c.*C);
x = x1 + t.*a;
y = y1 + t.*b;

Ztmp = [[-inf;F_FlatSurf(Sou,Bound_IN)],[F_FlatSurf(Sou,Bound_IN); inf]];
SouInd = find(Sou(3)>Ztmp(:,1) & Sou(3)<=Ztmp(:,2));
tmp = sortrows([A_Interf t'],2);
I_Interf = tmp(tmp(:,2)>0 & tmp(:,2)<=1,1);

t=[t(1:SouInd-1)';eps;t(SouInd:end)'];
x=[x(1:SouInd-1)';Sou(1);x(SouInd:end)'];
y=[y(1:SouInd-1)';Sou(2);y(SouInd:end)'];

Index = logical((t>0 & t<=1));
IND = (sortrows([Layers(Index) x(Index) y(Index) t(Index)],4));

Bound_OUT = Bound_IN(I_Interf,:);
I_Layer = IND(:,1);
YX0 = IND(2:end,2:3);

if (length(I_Layer)==1)
    TimeFunc = @(jSou,jRec,Vel,X0,jBound,options) F_RayTime_ISO_HOMO(jSou,jRec,Vel);
else
    TimeFunc = @(jSou,jRec,Vel,X0,jBound,options) F_RayTime_3D(jSou,jRec,Vel,X0,jBound,options);
end
end % F_InitRay