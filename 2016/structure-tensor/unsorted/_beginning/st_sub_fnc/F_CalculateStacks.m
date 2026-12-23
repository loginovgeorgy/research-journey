function [trigger] = F_CalculateStacks(trigger)

receiverCoordinates = trigger.receiverCoordinates;
eventDetectionTime = trigger.eventDetectionTime;
sigma = trigger.sigma;
ny = trigger.ny;
nt = trigger.nt;
nx = trigger.nx;
np = trigger.np;
dt = trigger.dt;

% Initiate outputs;
Stack_ST = zeros(nt,np);
Stack_MO = zeros(nt,np);
Lambda1 = zeros(nt,np);
Lambda2 = zeros(nt,np);
Lambda3 = zeros(nt,np);
dX = zeros(nt,np);
dY = zeros(nt,np);
dT = zeros(nt,np);
Px = zeros(nt,np);
Py = zeros(nt,np);

for jp = 1:np
   
    traces = trigger.traces(1:nt,(jp-1)*nx*ny + 1:(jp)*nx*ny);
    xRecUV = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
    
    [Stack,~,lam1,lam2,lam3,sdx,sdy,sdt] = F_Stensor4Patch(traces,nx,ny,nt,dt,xRecUV,sigma);
    
    %%% Stack by moveout correction
    tmp_timecurve = eventDetectionTime((jp-1)*nx*ny + 1:(jp)*nx*ny);
    [~,~,~,~,~,~,xRecXY] = F_uv2xy(xRecUV,nx,ny);
    iTau0 = F_GetInterpTau0(xRecXY,tmp_timecurve,nx,ny);
    timecurve = round((tmp_timecurve - iTau0)/dt);
    Stack2 = zeros(nt,1);
    for k = 1:nx*ny
        tmp = reshape(traces(:,k),[],1);
        tmp = circshift(tmp,-timecurve(k));
        Stack2 = tmp + Stack2;
    end
    Stack2(1:abs(min(timecurve))) = 0;
    Stack2(end - abs(max(timecurve))+1:end) = 0;
    %%% 
    
    %%% Fill output
    Stack_MO(:,jp) = reshape(Stack2,[],1);
    Stack_ST(:,jp) = reshape(Stack,[],1);
    Lambda1(:,jp) = reshape(lam1,[],1);
    Lambda2(:,jp) = reshape(lam2,[],1);
    Lambda3(:,jp) = reshape(lam3,[],1);
    dX(:,jp) = reshape(sdx,[],1);
    dY(:,jp) = reshape(sdy,[],1);
    dT(:,jp) = reshape(sdt,[],1);
    Px(:,jp) = reshape((-sdx./sdt),[],1);
    Py(:,jp) = reshape((-sdy./sdt),[],1);
end

trigger.Stack_ST = Stack_ST;
trigger.Stack_MO = Stack_MO;
trigger.Lambda1 = Lambda1;
trigger.Lambda2 = Lambda2;
trigger.Lambda3 = Lambda3;
trigger.dX = dX;
trigger.dY = dY;
trigger.dT = dT;
trigger.Px = Px;
trigger.Py = Py;

end % end F_CalculateStacks
