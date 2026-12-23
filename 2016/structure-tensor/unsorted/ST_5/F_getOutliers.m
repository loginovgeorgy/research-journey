function [tauOut,Outliers,temp,cons] =  F_getOutliers(tauIn,t,nonHypcoeff)

temp = abs(tauIn(:) - t(:));
cons = nonHypcoeff*median(temp);

Outliers = find(temp>cons);

tauOut = tauIn;
tauOut(Outliers) = t(Outliers);

end