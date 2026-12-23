function L = C_Lval(p,f1,t,relI)

if nargin<4  || isempty(relI)
    relI=1:length(f1);
end
f2=F_Envelope(t,p);
if isrow(f1)
    f1=f1';
end
if isrow(f2)
    f2=f2';
end
L=sum(abs(f1(relI)-f2(relI)).^2);
end