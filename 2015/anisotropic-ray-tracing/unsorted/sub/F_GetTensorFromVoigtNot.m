function Cijkl=F_GetTensorFromVoigtNot(Cij)
Cijkl=zeros(3,3,3,3);
for i=1:3
    for j=1:3
        for k=1:3
            for l=1:3
                p=i*(i==j)+(9-i-j)*(1-(i==j));
                q=k*(k==l)+(9-k-l)*(1-(k==l));
                Cijkl(i,j,k,l)=Cij(p,q);
            end
        end
    end
end