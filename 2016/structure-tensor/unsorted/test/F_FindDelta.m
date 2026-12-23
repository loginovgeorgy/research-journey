function delta = F_FindDelta(t,tau)


FMIN = @(delta,t,tau) fminsearch(@(delta) deltadiff(delta,t,tau),delta);
% FMIN = @(delta,t,tau) fminunc(@deltadiff,delta,[],t,tau);
% FMIN = @(m,xyz,f0,dt) lsqnonlin(@deltadiff,delta,[],[],[],t,tau);

delta = FMIN(0,t,tau);


    function temp = deltadiff(delta,t,tau)
        
        temp = sum((t(:)-(tau(:)+delta)).^2);
    end
end