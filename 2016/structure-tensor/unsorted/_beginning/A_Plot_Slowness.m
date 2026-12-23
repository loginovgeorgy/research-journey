
% load('event_00007200_2_raw.mat');

% trigger.traces = traces;
% trigger.sigma = 5;
% trigger.wsize = 50;
% trigger.gsr = 2;
% trigger.ny = 4;
% trigger.nz = 1000;
% trigger.nx = 12;
% trigger.np = 40;
% trigger.dt = .002;

%
% [Stack_ST,Stack_MO,UU,VV,WW,Value1,Value2,Value3] = ...
%     F_CalculateStacks(trigger);
% file = '00002514';

load('FullSynthetic.mat');
ny = triggerST.ny;
nz = triggerST.nz;
nx = triggerST.nx;
np = triggerST.np;
dz = triggerST.dz;

close all;
figure('color',[1 1 1])
rec = triggerST.receiverCoordinates;
dt = triggerST.dt;
iTau0 = round(iTau0/dt);

% [XX,YY] = meshgrid(...
%     linspace(min(rec(:,1)),max(rec(:,1)),50),...
%     linspace(min(rec(:,2)),max(rec(:,2)),50));
% 
% z00 = max([XX(:);YY(:)]);
% ISO = sqrt(z00^2 - (XX-0).^2 - (YY-0).^2);
% % [XX,YY,ISO] = (sphere(50));
% ISO(ISO<=0) = nan;
% ISO = -real(ISO);ISO = ISO-min(ISO(:));
% surf(XX,YY,ISO,'facecolor',[.4 .4 .4],'edgecolor','k')
% % surf(XX,YY,ISO*dz,'facecolor',[.4 .4 .4],'edgecolor','k')
% axis equal tight;
%%
iTau0add = iTau0;
for jp=1:40
    xRecIn = rec((jp-1)*nx*ny+1:(jp)*nx*ny,:);
    X1X3 = [xRecIn(1,:); xRecIn(12,:); xRecIn(48,:); xRecIn(37,:)];
    
    x0 = mean(xRecIn(:,1));
    y0 = mean(xRecIn(:,2));
    tmp = Value1(:,jp)./Value2(:,jp);
    %     ind = find(tmp>=15,1,'first');
    %     ind = find(tmp>=max(tmp));
    
    ind = iTau0(jp)-20;
    t =- UU(ind,jp)*(X1X3(:,1)-x0)/VV(ind,jp) - WW(ind,jp)*(X1X3(:,2)-y0)/VV(ind,jp);
    
    px = -UU(ind,jp)/VV(ind,jp);
    py = -WW(ind,jp)/VV(ind,jp);
    pz = -sqrt(1-px.^2 - py.^2);
    
    
    z0 = sqrt((iTau0add(jp)*dt*4000)^2 - (x0-0).^2 - (y0-0).^2)+3000;
    quiver3(x0,y0,z0,px,...
        py,pz,'MaxHeadSize',10,'AutoScaleFactor',500,'Color',[.1 .1 1]);hold on;
    
%     plot(xRecIn(:,1),xRecIn(:,2),'^k','markersize',5)
    plot3(x0,y0,z0,'.r');
%     fill3(X1X3(:,1),X1X3(:,2),t+ind*dz,[.5 .5 .5]);hold on;
% fill3(X1X3(:,1),X1X3(:,2),t+iTau0add(jp)*dz,[.4 .4 .4],'edgecolor','r');hold on;
% fill3(X1X3(:,1),X1X3(:,2),t+iTau0add(jp)*dz+1*dz,[.8 .8 .8],'edgecolor','none');hold on;
end
axis tight;
% plot([-4000 4000 4000 -4000],[4000 -4000 -4000 4000],'color','none')
%%


% %%
% grid on;
% set(gca,'zdir','normal')
% xlabel('X, m')
% ylabel('Y, m')
% zlabel('Time, s')
% set(gcf,'position',[9 39 944 957])
% set(gca,'fontsize',20,'fontweight','bold')
% % ztick = get(gca,'ztick');
% % ztick = (ztick/dz)*dt;
% % set(gca,'zticklabel',ztick);
% view(-36,12)
% box on;
% style = hgexport('factorystyle');
% % style.Bounds = 'loose';
% hgexport(gcf,'-clipboard',style,'applystyle',true);
% print -dbitmap  -clipboard