function [trigger,R_full,W_full,R_max,Dmer] = F_getFullStack(trigger)

%%% Unpack InPut
traces = trigger.PartialStack;
sampleFlatten = trigger.sampleFlatten;
averWindow = trigger.averWindow;
Wsigma = trigger.Wsigma;
dt = trigger.dt;
nonHypcoeff = trigger.nonHypcoeff;

%%% Initiate OutPut
[Ns, Np] = size(traces);
fullStack0 = zeros(Ns,Np);
prominence0 = zeros(Np,1);
Tau0 = zeros(Np,Np);
TauX = zeros(Np,Np);
%%% Get Patched Hyperboloid from the eventDetectionTime
[PatchedHyperboloid] = F_getPatchedHyperboloid(trigger);
PatchedHyperboloid = round(PatchedHyperboloid/dt) + 1;

Outliers0 = false(Np,Np);

R_full = zeros(2*Ns-1,Np,Np);
W_full = zeros(2*Ns-1,Np,Np);
R_max = zeros(Np,Np);

x = linspace(-(2*Ns-1) / 2, (2*Ns-1) / 2, (2*Ns-1));
W0 = exp(-x .^ 2 / (2 * Wsigma ^ 2));
W0 = W0' / max (W0);


nl=150;
beta=.010;
MER1_left=filter(ones(1,nl)/nl,1,traces.^2);
MER1_right=circshift(MER1_left,-nl+1);
E=MER1_right./(MER1_left+beta);
E([1:(nl-1),end-nl+1:end],:)=0;

Dmer = circshift(traces.^2,-nl/2+1);
% Dmer=(abs(traces).*E).^3;
for k1 = 1:Np
    
%     d1 = traces(:,k1).*Dmer(:,k1);
    d1 = traces(:,k1);
    tau_tmp = zeros(Np,1);
    for k2 = 1:Np

%         d2 = traces(:,k2).*Dmer(:,k2);
        d2 = traces(:,k2);
        R = xcorr(d1,d2);
        
        if ~isempty(PatchedHyperboloid)
            W = circshift(W0,-(PatchedHyperboloid(k2)-PatchedHyperboloid(k1)));
        else
            W = ones(size(R));
        end
%         l1 = trigger.Lambda1(:,k1);
%         l2 = trigger.Lambda1(:,k2);
%         W = xcorr(l1,l2);
%         l1 = Dmer(:,k1);
%         l2 = Dmer(:,k2);
%         W = xcorr(l1,l2);

        [xcor_max, i_tmp] = max(abs(R.*W));
        tau_tmp(k2) = Ns - i_tmp;
        
        W_full(:,k2,k1) = W;
        R_full(:,k2,k1) = R;
        R_max(k2,k1) = xcor_max;
    end
    TauX(:,k1) = reshape(tau_tmp,[],1);
    [tau_tmp,Outliers_tmp] =  F_getOutliers(tau_tmp,PatchedHyperboloid - PatchedHyperboloid(k1),nonHypcoeff);
    [prominence0(k1),fullStack0(:,k1)] = F_getProminenceV2(traces,tau_tmp - sampleFlatten,Outliers_tmp,averWindow);
    
    Outliers0(Outliers_tmp,k1) = true;
    Tau0(:,k1) = reshape(tau_tmp,[],1);
    
end

tmp = [(1:Np)' prominence0];
tmp(isnan(prominence0),:)=[];
tmp = flipud(sortrows(tmp,2));

Km = tmp(1:4,1);
% R_full = squeeze(R_full(:,:,Km));
% W_full = squeeze(W_full(:,:,Km));
R_max = R_max(:,Km);

trigger.Tau = Tau0(:,Km);
trigger.TauX = TauX(:,Km);
trigger.Outliers = Outliers0(:,Km);
trigger.prominence = prominence0(Km);
trigger.fullStack = fullStack0(:,Km);
trigger.Km = Km;
trigger.PatchedHyperboloid = PatchedHyperboloid - PatchedHyperboloid(Km(1));
end