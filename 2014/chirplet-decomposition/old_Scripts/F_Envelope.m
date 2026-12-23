function E=F_Envelope(t,p)
K=4;
E=p(1)*exp(-p(2)*(1-p(3)*tanh( K*(t-p(4)) )).*((t-p(4)).^2));