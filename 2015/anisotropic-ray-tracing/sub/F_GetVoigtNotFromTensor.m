function Bij=F_GetVoigtNotFromTensor(Aijkl)
Bij=zeros(6,6);
for i=1:3
    for j=1:3
        for k=1:3
            for l=1:3
                p=i*(i==j)+(9-i-j)*(1-(i==j));
                q=k*(k==l)+(9-k-l)*(1-(k==l));
                Bij(p,q)=Aijkl(i,j,k,l);
            end
        end
    end
end