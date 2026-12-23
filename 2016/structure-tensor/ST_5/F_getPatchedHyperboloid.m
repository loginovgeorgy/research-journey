function [PatchedHyperboloid,PatchedRec] = F_getPatchedHyperboloid(trigger)
eventDetectionTime = trigger.eventDetectionTime;
receiverCoordinates = trigger.receiverCoordinates;
ny = trigger.ny;
nx = trigger.nx;
np = trigger.np;


PatchedHyperboloid = zeros(np,1);
PatchedRec = zeros(np,3);
for jp = 1:np
    XYZ = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
    t = eventDetectionTime((jp-1)*nx*ny+1:(jp)*nx*ny);
    
    x = XYZ(:,1);y = XYZ(:,2);z = XYZ(:,3);
    x(isnan(t)) = [];y(isnan(t)) = [];z(isnan(t)) = [];t(isnan(t)) = [];
    
    PatchedHyperboloid(jp) = median(t);
    PatchedRec(jp,:) = [mean(x) mean(y) mean(z)];
end

end

% % % for jp = 1:np
% % %     XYZ = receiverCoordinates((jp-1)*nx*ny+1:(jp)*nx*ny,:);
% % %     time = eventDetectionTime((jp-1)*nx*ny+1:(jp)*nx*ny);
% % %     
% % %     XY = XYZ(:,1:2);
% % %     z = XYZ(:,3);
% % %     nxi = (nx)*1;
% % %     nyi = (ny)*2;
% % %     if mod(nxi,2)==0;nxi = (nxi+1);end
% % %     if mod(nyi,2)==0;nyi = (nyi+1);end
% % %     
% % %     xx0 = XY(1:nx,1);
% % %     xx1 = linspace(xx0(1),xx0(end),nxi);
% % %     xx0 = linspace(xx0(1),xx0(end),nx);
% % %     
% % %     yy0 = XY(1:nx:end,2);
% % %     yy1 = linspace(yy0(1),yy0(end),nyi);
% % %     yy0 = linspace(yy0(1),yy0(end),ny);
% % %     
% % %     [XX,YY] = meshgrid(xx0,yy0);
% % %     [Xq,Yq] = meshgrid(xx1,yy1);
% % %     TT = permute(reshape(time,nx,ny),[2 1]);
% % %     ZZ = permute(reshape(z,nx,ny),[2 1]);
% % %     Tq = interp2(XX,YY,TT,Xq,Yq,'line');
% % %     Zq = interp2(XX,YY,ZZ,Xq,Yq,'line');
% % %     
% % %     PatchedHyperboloid(jp) = (Tq(ceil(nyi/2),ceil(nxi/2)));
% % %     PatchedRec(jp,:) = [...
% % %         Xq(ceil(nyi/2),ceil(nxi/2))...
% % %         Yq(ceil(nyi/2),ceil(nxi/2))...
% % %         Zq(ceil(nyi/2),ceil(nxi/2))];
% % % end