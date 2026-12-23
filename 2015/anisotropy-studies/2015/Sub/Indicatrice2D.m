%% Isohronos
function f=Indicatrice2D(Cij,ro,qur,varargin)

SymAxes=[0 0 1];
% dN=(2*pi)/qur;
dN=0;
if ~isempty(varargin);
    betta=varargin{1};
else
%     to=2*pi;
    betta=linspace(0,2*pi,qur);
end


RP=zeros(1,qur);RSV=RP;RSH=RP;
PhP=zeros(1,qur);PhSV=RP;PhSH=RP;
PhindP=zeros(3,qur);PhindSV=zeros(3,qur);PhindSH=zeros(3,qur);
RindP=zeros(3,qur);RindSV=zeros(3,qur);RindSH=zeros(3,qur);
thPr=zeros(1,qur);thSVr=zeros(1,qur);thSHr=zeros(1,qur);
thPp=zeros(1,qur);thSVp=zeros(1,qur);thSHp=zeros(1,qur);

%% Calculate
for ibet=1:qur
    n=[sin(betta(ibet)),0,cos(betta(ibet))]';
% n=[cos(betta(ibet)),0,sin(betta(ibet))]';
    n=n/norm(n);
    G = zeros(3, 3);
    for i=1:3
        for j=1:3
            for k=1:3
                for l=1:3
                    p=i*(i==j)+(9-i-j)*(1-(i==j));
                    q=k*(k==l)+(9-k-l)*(1-(k==l));
                    G(j,l)=G(j,l)+Cij(p,q)*n(i)*n(k);
                end
            end
        end
    end
        [PolZat,PhVel]=(eigs(G));
    PolZat=real(PolZat);
    PhVel=diag(sqrt(real(PhVel)/ro));
    if dot(PolZat(:,1), n) < 0
        PolZat(:,1)=-PolZat(:,1);
    end
    
    pP=PolZat(:,1)';
    vP=PhVel(1);
    
    if abs(dot(PolZat(:,3),SymAxes))<=1e-5
        pSH=PolZat(:,3)';pSV=PolZat(:,2)';
        vSV=PhVel(2);vSH=PhVel(3);
    else
        pSH=PolZat(:,2)';pSV=PolZat(:,3)';
        vSV=PhVel(3);vSH=PhVel(2);
    end
    PhP(ibet)=vP;PhSV(ibet)=vSV;PhSH(ibet)=vSH;
    
    PhindP(:,ibet)=n'*vP;
    PhindSV(:,ibet)=n'*vSV;
    PhindSH(:,ibet)=n'*vSH;
    grP=zeros(3,1);grSV=zeros(3,1);grSH=zeros(3,1);
    for i=1:3
        for j=1:3
            for k=1:3
                for l=1:3
                    p=i*(i==j)+(9-i-j)*(1-(i==j));
                    q=k*(k==l)+(9-k-l)*(1-(k==l));
                    grP(i)=grP(i)+Cij(p,q)*n(k)*pP(j)*pP(l);
                    grSV(i)=grSV(i)+Cij(p,q)*n(k)*pSV(j)*pSV(l);
                    grSH(i)=grSH(i)+Cij(p,q)*n(k)*pSH(j)*pSH(l);
                end
            end
        end
    end
    grP=grP/vP/ro;grSV=grSV/vSV/ro;grSH=grSH/vSH/ro;
    
    thPp(ibet)=atan2((pP(1)),pP(3));
    thSVp(ibet)=atan2((pSV(1)),pSV(3));
    thSHp(ibet)=atan2((pSH(1)),pSH(3));
    
    RP(ibet)=norm(grP,2);
    RSV(ibet)=norm(grSV,2);
    RSH(ibet)=norm(grSH,2);
    
    RindP(:,ibet)=grP';
    RindSV(:,ibet)=grSV';
    RindSH(:,ibet)=grSH';
    
    thPr(ibet)=MyArTan((grP(1)),grP(3));
    thSVr(ibet)=MyArTan((grSV(1)),grSV(3));
    thSHr(ibet)=MyArTan((grSH(1)),grSH(3));
end


f=struct('RP',RP,'RSV',RSV,'RSH',RSH,'PhP',PhP,'PhSV',PhSV,'PhSH',PhSH,'PhindP',PhindP,'PhindSV',PhindSV,...
    'RindP',RindP,'RindSV',RindSV,'RindSH',RindSH,'thPr',thPr,'thSVr',thSVr,'thSHr',thSHr,'thPp',thPp,'thSVp',thSVp,'thSHp',thSHp,...
    'betta',betta,'PhindSH',PhindSH);
end