function Cijkl=F_RotateTensor(C,A)
Cijkl=zeros(3,3,3,3);
for i=1:3
    for j=1:3
        for k=1:3
            for l=1:3
                
                for i1=1:3
                    for j1=1:3
                        for k1=1:3
                            for l1=1:3
%                                 Cijkl(i,j,k,l)=Cijkl(i,j,k,l)+C(i1,j1,k1,l1)*A(i1,i)*A(j1,j)*A(k1,k)*A(l1,l);
                                Cijkl(i,j,k,l)=Cijkl(i,j,k,l)+A(i,i1)*A(j,j1)*A(k,k1)*A(l,l1)*C(i1,j1,k1,l1);
                            end
                        end
                    end
                end
                
            end
        end
    end
end