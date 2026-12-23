function [trigger, StackPlane] = F_getPartialStacks(trigger)

receiverCoordinates = trigger.receiverCoordinates;
eventDetectionTime = trigger.eventDetectionTime;
sigma = trigger.sigma;
ny = trigger.ny;
nt = trigger.nt;
nx = trigger.nx;
np = trigger.np;
dt = trigger.dt;

% Initiate OutPut;
PatchCenter = zeros(np,3);
PartialStack = zeros(nt,np);PartialStack2 = zeros(nt,np);PartialStack3 = zeros(nt,np);
StackPlane = zeros(nt,nx*ny,np);

Lambda1 = zeros(nt,np);
Lambda2 = zeros(nt,np);
Lambda3 = zeros(nt,np);

dX = zeros(nt,np);
dY = zeros(nt,np);
dT = zeros(nt,np);

Px = zeros(nt,np);
Py = zeros(nt,np);

for jp = 1:np
    
    %%% Get InPut
    PatchTraces = trigger.traces(1:nt,(jp-1)*nx*ny + 1:(jp)*nx*ny);
    PatchRecUV = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
    PatchTime = eventDetectionTime((jp-1)*nx*ny+1:(jp)*nx*ny);
    
    MissingTrace = isnan(PatchTime);
    %%% Get Patch Stack
    [PatchStack,lam1,lam2,lam3,Patch_dx,Patch_dy,Patch_dt,PatchStackPlane,Stack2,Stack3] =...
        F_getPatchStack(PatchTraces,PatchRecUV,nx,ny,nt,dt,sigma,MissingTrace);

    %%% Fill OutPut
    PatchCenter(jp,:) = reshape(mean(PatchRecUV),1,[]);
    PartialStack(:,jp) = reshape(PatchStack,[],1);
    StackPlane(:,:,jp) = PatchStackPlane;
    
    Lambda1(:,jp) = reshape(lam1,[],1);
    Lambda2(:,jp) = reshape(lam2,[],1);
    Lambda3(:,jp) = reshape(lam3,[],1);
    
    dX(:,jp) = reshape(Patch_dx,[],1);
    dY(:,jp) = reshape(Patch_dy,[],1);
    dT(:,jp) = reshape(Patch_dt,[],1);
    Px(:,jp) = -reshape((Patch_dx./Patch_dt),[],1);
    Py(:,jp) = -reshape((Patch_dy./Patch_dt),[],1);
    
    
    PartialStack2(:,jp) = reshape(Stack2,[],1);
    PartialStack3(:,jp) = reshape(Stack3,[],1);
end

trigger.PatchCenter = PatchCenter;
trigger.PartialStack2 = PartialStack2;
trigger.PartialStack3 = PartialStack3;
trigger.PartialStack = PartialStack;
trigger.Lambda1 = Lambda1;
trigger.Lambda2 = Lambda2;
trigger.Lambda3 = Lambda3;
trigger.dX = dX;
trigger.dY = dY;
trigger.dT = dT;
trigger.Px = Px;
trigger.Py = Py;

end % end F_getPartialStack
