function [Ap, Ep, Fp] = F_Signal(t,p)
Ep = F_Envelope(t,p);
Fp = F_Periods(t,p);
Ap = Ep.*Fp;