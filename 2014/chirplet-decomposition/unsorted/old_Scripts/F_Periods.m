function F = F_Periods(t,p)
F=cos(p(5)*(t-p(4))+p(6)*(t-p(4)).^2+p(7));