clear variables;close all;
nx1 = 12;
nx2 = 1500;
nx3 = 4;
% load('Stack.mat')
% load('event_00007200_2_raw.mat');
load('FullSynthetic.mat');
receiverCoordinates = receiverCoordinates'*.3048;
receiverCoordinates(:,1) = receiverCoordinates(:,1) - mean(receiverCoordinates(:,1));
receiverCoordinates(:,2) = receiverCoordinates(:,2) - mean(receiverCoordinates(:,2));
receiverCoordinates(:,3) = 0;
dx2 = .002*12500;
receiverCoordinates = receiverCoordinates';
% iTau0 = round(iTau0/triggerST.dt);
for patch = 1:40
    [~,ind] = max(Value(:,patch));
% ind = iTau0(patch)-20;
    RecV = receiverCoordinates(:,(patch-1)*nx1*nx3+1:(patch)*nx1*nx3)';
    
    x01 = RecV(1,1);
    x03 = RecV(1,2);
    RecV(:,1) = RecV(:,1) - x01;
    RecV(:,2) = RecV(:,2) - x03;
    
    ev1 = RecV(nx1,1:2) - RecV(1,1:2);
    ev3 = RecV((nx3-1)*nx1+1,1:2) - RecV(1,1:2);
    ev1 = reshape(ev1/norm(ev1),1,[]);
    ev3 = reshape(ev3/norm(ev3),1,[]);
    
    AV = [ev1 0;ev3 0;0 0 1;];AX = (AV^(-1));
    
    RecX = RecV*AX;
    
    dv1 = sqrt(sum((RecV(2,1:2) - RecV(1,1:2)).^2));
    dv3 = sqrt(sum((RecV(nx1+1,1:2) - RecV(1,1:2)).^2));
    
    dx1 = RecX(2,1) - RecX(1,1);dx3 = RecX(nx1+1,2) - RecX(1,2);
    x1 = (0:nx1-1)*dx1;
    x3 = (0:nx3-1)*dx3;
    x2 = (0:nx2-1)*dx2;
    
    X1X3 = [RecX(1,:); RecX(12,:); RecX(48,:); RecX(37,:)];
    
    t = U(ind,patch)*(X1X3(:,1))/V(ind,patch) - W(ind,patch)*(X1X3(:,2))/V(ind,patch);
    t = t-min(t);
    
%     rows = round(t/dx2)+ind;
%     ind1 = find(rows>0 & rows<nx2);
%     rows = rows(ind1);
%     cols = nX1X2(ind1,1);
%     slic = nX1X2(ind1,2);
    
    fill3(X1X3(:,1)+x01,X1X3(:,2)+x03,t,[.5 .5 .5]);hold on;
    quiver3(mean(X1X3(:,1))+x01,mean(X1X3(:,2))+x03,mean(t),U(ind,patch),W(ind,patch),V(ind,patch),...
    'MaxHeadSize',100,'AutoScaleFactor',10,'Color',[0 0 1]);hold on;
% disp()
end
grid on;
axis equal