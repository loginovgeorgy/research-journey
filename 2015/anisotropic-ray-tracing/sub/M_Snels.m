function temp=M_Snels(x0,ABCD,Sou,Rec,Vel)

XYZ=[Sou;x0 F_FlatS(x0,ABCD);Rec];
f=zeros(size(ABCD,1),3);
for i_b=1:size(ABCD,1)
    n=ABCD(i_b,1:3);n=n/norm(n);
    p1=XYZ(i_b+1,:)-XYZ(i_b,:);p1=p1/norm(p1)/Vel(ABCD(i_b,5));
    p2=XYZ(i_b+2,:)-XYZ(i_b+1,:);p2=p2/norm(p2)/Vel(ABCD(i_b,6));
    pr_p1=cross(n,p1);pr_p2=cross(n,p2);
    f(i_b,:)=(pr_p1-pr_p2);
end
temp=sqrt(sum((f(:)).^2));
end