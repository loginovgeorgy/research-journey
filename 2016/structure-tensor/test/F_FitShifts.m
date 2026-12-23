function [op_tshift,outlier,correct,f3,f2,m_st] =  F_FitShifts(xyz,f0,dt,gs)

% m0 = [mean(xyz(:,1)) mean(xyz(:,2)) 10000 12500];
% m0 = [mean(xyz(:,1)) mean(xyz(:,2)) 10000];
m0 = [mean(xyz(:,1)) mean(xyz(:,2))];
% FMIN = @(m,xyz,f0,dt) fminsearch(@(m) M_hyperbola(m,xyz,f0,dt),m);
FMIN = @(m,xyz,f0,dt) fminunc(@M_hyperbola,m,[],xyz,f0,dt);
% FMIN = @(m,xyz,f0,dt) lsqnonlin(@M_hyperbola,m,[],[],[],xyz,f0,dt);

m_st = FMIN(m0,xyz,f0,dt);
f_st = hyperbola(xyz,m_st);
f_st = round((f_st - min(f_st))/dt);


temp0 = abs(f0(:) - gs(:));
cons = 3*median(temp0);


xyz1 = xyz;f1 = f0; temp1 = temp0;
outlier = [];
correct = (1:length(f0))';
while ~isempty(find(temp1>cons,1)) && length(f1)>10
    f1 = f1 - min(f1);
    m_st = FMIN(m0,xyz1,f1,dt);
    f2 = hyperbola(xyz1,m_st);
    f2 = round((f2 - min(f2))/dt);
    temp1 = abs(f1(:) - f2(:));
    
    i_out = find(temp1>cons);
    xyz1(i_out,:) = [];
    f1(i_out) = [];
    
    outlier = [outlier; correct(i_out)];
    correct(i_out) = [];
end

f2 = hyperbola(xyz1,m_st);
    f2 = round((f2 - min(f2))/dt);
    
f3 = hyperbola(xyz,m_st);
f3 = round((f3 - min(f3))/dt);

op_tshift = f0;
op_tshift(outlier) = f3(outlier);
% tmp = zeros(size(f0));
% tmp(outlayer) = 1;