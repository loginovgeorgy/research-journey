function delta = F_getDeltaT(t,tau,outliers)


FMIN = @(delta,t,tau) fminsearch(@(delta) deltadiff(delta,t,tau),delta);
% FMIN = @(delta,t,tau) fminunc(@deltadiff,delta,[],t,tau);
% FMIN = @(delta,t,tau) lsqnonlin(@deltadiff,delta,[],[],[],t,tau);

t(outliers) = [];
tau(outliers) = [];

delta = FMIN(0,t,tau);


    function temp = deltadiff(delta,t,tau)
        
        temp = sum((t(:)-(tau(:)+delta)).^2);
    end
end