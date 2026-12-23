clear all; close all;

v1 = 2;
v2 = 1;
alp = reshape(linspace(0.01,pi/2,360),[],1);
n = [sin(alp) cos(alp)];
sou = [0 0];
lay = [0  .5];

t0 = .55;
al = lay(1);
bl = lay(2);
x = 1; y = 2;
XC = nan(length(n),1);
L = nan(size(n));
for k = 1:size(n,1)
    rec = n(k,:);
    ar = (sou(y) - rec(y)) / (sou(x) - rec(x));
    br = (rec(y)*sou(x) - sou(y)*rec(x)) / (sou(x) - rec(x));
    
    xc = (br - bl) / (al - ar);
    XC(k) = xc;
    yc = al*xc+bl;
    l0 = sqrt(xc^2+yc^2);
    if t0*v1 >= l0
        plot([0 xc],[0 al*xc+bl],'k');hold on;
        rl = t0*v1 - norm([xc, al*xc+bl]);
        
        sin2 = sin(alp(k))*v2/v1;
        xl = rl*sin2;
        yl = rl*sqrt(1-sin2^2);
%         xl = v2 * xc / v1;
%         yl = sqrt(rl^2-xl^2);
%         disp([alp(k)*180/pi xl yl])
% disp([k yl])
        plot([xc xc+xl],[al*xc+bl  al*xc+bl+yl],'k');hold on;
        L(k,:) = [xc+xl al*xc+bl+yl];
    else
        L(k,:) = rec;
%         plot([0 rec(x)],[0 rec(y)],'k');hold on;
    end
    
%     plot([0 rec(x)],[0 rec(y)],'k');hold on;
    
end
plot([0 1],[bl bl],'b');hold on;
% plot(XC,ones(size(XC))*bl,'or');
plot(L(:,x),L(:,y))
axis equal
% axis([0 1 0 1])

% Bound_IN = sortrows(Bound_IN,3);
% A = Bound_IN(:,1)';
% C = Bound_IN(:,2)';
% D = Bound_IN(:,3)';
% 
% NB = size(Bound_IN,1);
% Layers = (1:(NB+1))';
% A_Interf = (1:NB)';
% 
% x1 = repmat(Sou(1),1,NB);
% z1 = repmat(Sou(2),1,NB);
% 
% a = repmat((Rec(1)-Sou(1)),1,NB);
% c = repmat((Rec(2)-Sou(2)),1,NB);
% 
% t = (D-A.*x1-C.*z1)./(a.*A+c.*C);
% x = x1 + t.*a;
% 
% Ztmp = [[-inf;F_FlatLine(Sou,Bound_IN)],[F_FlatLine(Sou,Bound_IN); inf]];
% SouInd = find(Sou(2)>Ztmp(:,1) & Sou(2)<=Ztmp(:,2));
% tmp = sortrows([A_Interf t'],2);
% I_Interf = tmp(tmp(:,2)>0 & tmp(:,2)<=1,1);
% 
% t=[t(1:SouInd-1)';eps;t(SouInd:end)'];
% x=[x(1:SouInd-1)';Sou(1);x(SouInd:end)'];
% 
% Index = logical((t>0 & t<=1));
% IND = (sortrows([Layers(Index) x(Index) t(Index)],3));
% 
% Bound_OUT = Bound_IN(I_Interf,:);
% I_Layer = IND(:,1);
% YX0 = IND(2:end,2);