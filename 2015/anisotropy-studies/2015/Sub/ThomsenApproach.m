function f=ThomsenApproach(Ani,qur)
% dN=(2*pi)/qur;
dN=0;
betta=linspace(0,360,361)*pi/180;
Vp0=Ani(1);
Vs0=Ani(2);
eps=Ani(3);
del=Ani(4);
gam=Ani(5);

RP=Vp0*(1+(del*(sin(betta).^2).*(cos(betta).^2))+eps*(sin(betta).^4));
RSV=Vs0*(1+((Vp0/Vs0).^2)*(eps-del)*(sin(betta).^2).*(cos(betta).^2));
RSH=Vs0*(1+gam*(sin(betta).^2));
tanfiP=(tan(betta).*(1+2*del+4*(eps-del)*(sin(betta).^2)));
tanfiSH=(tan(betta)*(1+2*gam));
tanfiSV=(tan(betta).*(1+2*((Vp0*Vp0)/(Vs0*Vs0))*(eps-del)*(1-2*sin(betta).^2)));

fiP = Conversion(tanfiP);
fiSH = Conversion(tanfiSH);
fiSV = Conversion(tanfiSV);

RindP=repmat(RP,3,1).*[sin(fiP);zeros(size(fiP));cos(fiP)];
RindSV=repmat(RSV,3,1).*[sin(fiSH);zeros(size(fiSH));cos(fiSH)];
RindSH=repmat(RSH,3,1).*[sin(fiSV);zeros(size(fiSV));cos(fiSV)];




f=struct('RP',RP,'RSV',RSV,'RSH',RSH,'RindP',RindP,...
    'RindSV',RindSV,'RindSH',RindSH,'betta',betta,'fiSH',fiSH,'fiP',fiP,'fiSV',fiSV,...
    'tanfiP',tanfiP,'tanfiSH',tanfiSH,'tanfiSV',tanfiSV);
end

    function Ang = Conversion(tang)
        tmp1 = atan(tang(1:91));
        tmp1(tmp1>pi/2) = pi-tmp1(tmp1>pi/2);tmp1(tmp1<0)=tmp1(tmp1<0)+pi;
        Ang = tmp1;
        tmp1 = atan(tang(92:181));
        tmp1(tmp1>pi) = pi-tmp1(tmp1>pi);tmp1(tmp1<pi/2)=tmp1(tmp1<pi/2)+pi;
        Ang = [Ang tmp1];
        tmp1 = atan(tang(182:271));
        tmp1(tmp1>2*pi/3) = pi-tmp1(tmp1>2*pi/3);tmp1(tmp1<pi)=tmp1(tmp1<pi)+pi;
        Ang = [Ang tmp1];
        tmp1 = atan(tang(272:361));
        tmp1(tmp1>2*pi) = pi-tmp1(tmp1>2*pi);tmp1(tmp1<2*pi/3)=tmp1(tmp1<2*pi/3)+2*pi;
        Ang = [Ang tmp1];
    end
    
    
    
    % c11=Cij(1,1);
% c33=Cij(3,3);
% c13=Cij(1,3);
% c44=Cij(4,4);
% c66=Cij(6,6);
% dN=(2*pi)/qur;
% betta=linspace(0,dN+pi,qur);
% M=((c11-c44)*(sin(betta).^2-(c33-c44)*cos(betta).^2)).^2+...
%     ((c13+c44)^2)*(sin(2*betta).^2);
% M=sqrt(M);
% RP=c11*(sin(betta).^2)+c33*(cos(betta).^2)+c44+M;
% RP=real(sqrt(RP/2/ro));
%
% RSV=c11*(sin(betta).^2)+c33*(cos(betta).^2)+c44-M;
% RSV=real(sqrt(RSV/2/ro));
%
% RSH=c66*(sin(betta).^2)+c44*(cos(betta).^2);
% RSH=real(sqrt(RSH/ro));