function [time_shift, prominence, tracesMov, fullStack, xcorr_full,OUTlier,Inlier,xcorr_full2, croscor_max] =...
    F_CrossCorrelations(data,EMO,flatten)

[Ns, Np] = size(data);
fullStack = zeros(Ns,Np);

prominence = zeros(Np,1);

time_shift = zeros(Np,Np);
croscor_max = zeros(Np,Np);
OUTlier = false(Np,Np);
Inlier = false(Np,Np);
xcorr_full = zeros(2*Ns-1,Np,Np);
xcorr_full2 = zeros(2*Ns-1,Np,Np);
tracesMov = zeros(Ns,Np,Np);

sigma = 80;
% wsize = round(50*sqrt(-2*log(.2)));
x = linspace(-(2*Ns-1) / 2, (2*Ns-1) / 2, (2*Ns-1));
gaussFilter = exp(-x .^ 2 / (2 * sigma ^ 2));
gaussFilter = gaussFilter' / max (gaussFilter); % normalize
% gaussFilter = repmat(reshape(gaussFilter,[],1),1,Np);
% gaussFilter = F_MoveTraces(gaussFilter, hyperbola);
for k1 = 1:40
    tr1 = data(:,k1);

    for k2 = 1:40
        tr2 = data(:,k2); 
        xcor_tmp = xcorr(tr1,tr2);
        if ~isempty(EMO)
            gF = circshift(gaussFilter,-(EMO(k2)-EMO(k1)));
        else
            gF = ones(size(xcor_tmp));
        end
        [xcor_max, i_tmp] = max(abs(xcor_tmp.*gF));
        i_max = Ns - i_tmp;
        
        xcorr_full2(:,k1,k2) = gF;
        xcorr_full(:,k1,k2) = xcor_tmp;
        time_shift(k1,k2) = i_max;
        croscor_max(k1,k2) = xcor_max;
    end
    xcortime = time_shift(k1,:);
    hyperb = EMO - EMO(k1);
    [xcortime,outlier,correct] =  F_FitShifts_2(xcortime(:),hyperb(:));
%     outlier = [];correct = [];
    [prominence(k1),tracesMov(:,:,k1), fullStack(:,k1)] = F_getProminence(data,xcortime,flatten,outlier);
    OUTlier(k1,outlier) = true;
    Inlier(k1,correct) = true;
    time_shift(k1,:) = xcortime;
end
