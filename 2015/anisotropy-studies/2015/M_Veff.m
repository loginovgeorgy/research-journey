function temp=M_Veff(V0,TimeObs,R)
Time=R./V0;

temp=sqrt(sum((TimeObs-Time).^2));
end