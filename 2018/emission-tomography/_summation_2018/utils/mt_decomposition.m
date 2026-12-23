function [vol, dc, clvd] = mt_decomposition(m)
[vector,diag_m]=eig(m);	
    values_total = eig(m);
%----------------------------------------------------------------------------------------
% isotropic part of the moment tensor
%----------------------------------------------------------------------------------------
    volumetric = 1./3.*trace(diag_m);
    m_volumetric = volumetric*eye(3); 
%----------------------------------------------------------------------------------------
% deviatoric part of the moment tensor
%----------------------------------------------------------------------------------------
    m_deviatoric = diag_m - m_volumetric; 
%----------------------------------------------------------------------------------------
% eigenvalues of the deviatoric part of the moment tensor
%----------------------------------------------------------------------------------------
    value_dev = eig(m_deviatoric);
%----------------------------------------------------------------------------------------
% calculation of ISO, DC and CLVD
%----------------------------------------------------------------------------------------
    [abs_values,j]=sort(abs(value_dev));

    maximum_value = value_dev(j(3)); 
    medium_value  = value_dev(j(2));
    minimum_value = value_dev(j(1));

    max_value_m = max(abs(values_total));

    % ISO component
    vol=100*volumetric/max_value_m;

    % CLVD component
    epsilon = -minimum_value/maximum_value;
    clvd = 2*sign(maximum_value)*epsilon.*(100-abs(vol));

    % DC component
    dc = 100-abs(vol)-abs(clvd);
    
end