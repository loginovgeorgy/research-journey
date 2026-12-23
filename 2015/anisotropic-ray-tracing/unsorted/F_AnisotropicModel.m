%% Isohronos
function VM = F_AnisotropicModel(par)
SymetryAxis = [0 0 1];

alfa = (0:180)*pi/180;
betta = alfa;
nal = length(alfa);
nbet = length(betta);

for lay=1:size(par,1)
    if size(par,2)==5
        [Cij] = thomsen2Cij(par(lay,:));
    else
        Cij=par;
    end
    


    Velphase1 = zeros(nal,nbet);
    Velphase2 = zeros(nal,nbet);
    Velphase3 = zeros(nal,nbet);
    
    Velray1 = zeros(nal,nbet);
    Velray2 = Velray1;
    Velray3 = Velray1;
    
    xy1 = zeros(3,nal,nbet);
    xy2 = zeros(3,nal,nbet);
    xy3 = zeros(3,nal,nbet);
    
    xyt1 = zeros(3,nal,nbet);
    xyt2 = zeros(3,nal,nbet);
    xyt3 = zeros(3,nal,nbet);
    
    phi1 = zeros(nal,nbet);
    phi2 = zeros(nal,nbet);
    phi3 = zeros(nal,nbet);
    
    thetta1 = zeros(nal,nbet);
    thetta2 = zeros(nal,nbet);
    thetta3 = zeros(nal,nbet);
    
    
    %% Calculate
    for ial=1:nal
        for ibet=1:nbet
            n = [sin(betta(ibet))*cos(alfa(ial)); sin(betta(ibet))*sin(alfa(ial)); cos(betta(ibet))];
            G = zeros(3, 3);
            for ii = 1:3
                for jj = 1:3
                    for kk = 1:3
                        for ll = 1:3
                            p = ii*(ii==jj)+(9-ii-jj)*(1-(ii==jj));
                            q = kk*(kk==ll)+(9-kk-ll)*(1-(kk==ll));
                            G(jj,ll) = G(jj,ll)+Cij(p,q)*n(ii)*n(kk);
                        end
                    end
                end
            end
            
            [V,D]=(eigs(G));
            V=real(V);
            D=sqrt(abs(real(D)));
            
            if n'*V*n<0
                V=-V;
            end
            
            pP=V(:,1)';
            vP=D(1,1);
            
            if abs(dot(V(:,3),SymetryAxis))<=1e-5
                pSH=V(:,3)';
                pSV=V(:,2)';
                vSV=D(2,2);
                vSH=D(3,3);
            else
                pSH=V(:,2)';
                pSV=V(:,3)';
                vSV=D(3,3);
                vSH=D(2,2);
            end
            
            Velphase1(ial,ibet)=vP;
            Velphase2(ial,ibet)=vSV;
            Velphase3(ial,ibet)=vSH;
            
            xy1(:,ial,ibet)=n'*Velphase1(ial,ibet);
            xy2(:,ial,ibet)=n'*Velphase2(ial,ibet);
            xy3(:,ial,ibet)=n'*Velphase3(ial,ibet);
            
            velg1=zeros(3,1);
            velg2=zeros(3,1);
            velg3=zeros(3,1);
            
            for ii=1:3
                for jj=1:3
                    for kk=1:3
                        for ll=1:3
                            p=ii*(ii==jj)+(9-ii-jj)*(1-(ii==jj));
                            q=kk*(kk==ll)+(9-kk-ll)*(1-(kk==ll));
                            velg1(ii)=velg1(ii)+Cij(p,q)*n(kk)*pP(jj)*pP(ll);
                            velg2(ii)=velg2(ii)+Cij(p,q)*n(kk)*pSV(jj)*pSV(ll);
                            velg3(ii)=velg3(ii)+Cij(p,q)*n(kk)*pSH(jj)*pSH(ll);
                        end
                    end
                end
            end
            velg1=velg1/vP;
            velg2=velg2/vSV;
            velg3=velg3/vSH;
            %             velg1(velg1<=eps*100)=0;
            %             velg2(velg2<=eps*100)=0;
            %             velg3(velg3<=eps*100)=0;
            
            Velray1(ial,ibet) = norm(velg1,2);
            Velray2(ial,ibet) = norm(velg2,2);
            Velray3(ial,ibet) = norm(velg3,2);
            
            xyt1(:,ial,ibet) = velg1';
            xyt2(:,ial,ibet) = velg2';
            xyt3(:,ial,ibet) = velg3';
            
            phi1(ial,ibet) = (atan2(velg1(2),velg1(1)));
            thetta1(ial,ibet) = acos(velg1(3)/norm(velg1,2));
            

            %             [az,pol]=cart2sph(velg2(1),velg2(2),velg2(3));
            %             phi2(ial,ibet)=az;
            %             thetta2(ial,ibet)=pol;
            
            phi2(ial,ibet) = (atan2(velg2(2),velg2(1)));
            thetta2(ial,ibet) = atan2(sqrt(velg2(1)^2+velg2(2)^2),velg2(3));
            
            phi3(ial,ibet) = (atan2(velg3(2),velg3(1)));
            thetta3(ial,ibet) = acos(velg3(3)/norm(velg3,2));
        end
    end
    
    VM(lay).phi(:,:,1)=(phi1);
    VM(lay).phi(:,:,2)=(phi2);
    VM(lay).phi(:,:,3)=(phi3);
    
    VM(lay).thetta(:,:,1)=(thetta1);
    VM(lay).thetta(:,:,2)=(thetta2);
    VM(lay).thetta(:,:,3)=(thetta3);
    
    VM(lay).Velray(:,:,1)=Velray1;
    VM(lay).Velray(:,:,2)=Velray2;
    VM(lay).Velray(:,:,3)=Velray3;
    
    VM(lay).alfa=alfa;
    VM(lay).betta=betta;

end

end

function [Cij] = thomsen2Cij(Ani)
%% Settings and defaults

%% Calculate the stiffnesses
c33 = Ani(1)^2;   c11 = c33*(1 + 2*Ani(3));   
c55 = Ani(2)^2;   c66 = c55*(1 + 2*Ani(5));

cc = (c33 - c55)*(2*Ani(4)*c33 + c33 - c55);
if cc > 0      
    c13 = sqrt(cc) - c55;
else 
    c13 = 0;
end
%% Construct Cij's 
Cij = zeros(6, 6);
Cij(1,1) = c11;   Cij(1,2) = c11 - 2*c66;   Cij(1,3) = c13;
Cij(2,2) = c11;           Cij(2,3) = c13;
Cij(3,3) = c33;
Cij(4,4) = c55;   Cij(5,5) = c55;           Cij(6,6) = c66;

Cij = symMat(Cij);   % fill the symmetric part

function [Msym] = symMat(Minp)

[n, ~] = size(Minp);
%% Fill the symmetric part
Msym = Minp;
for i = 1:n
    for j = 1:i-1
        Msym(i,j) = Msym(j,i);
    end;
end;

end 

end   % of the function