function Plot_Model(Model)
XLIMS=[min([Model.Reciever(:,1); Model.Reciever(:,2); Model.Source(:,1)]) ...
    max([Model.Reciever(:,1); Model.Reciever(:,2); Model.Source(:,1)])];

figure('color',[1 1 1],'Name','Model','tag','Figure_Model')
% subplot(2,5,[1,2,6,7])
X=[XLIMS(1:2) XLIMS(2) XLIMS(1)];
Y=[XLIMS(1) XLIMS(1) XLIMS(2) XLIMS(2)];
for k=1:size(Model.Bound,1)
    Z=F_FlatS2(X,Y,Model.Bound(k,:));
    fill3(X,Y,Z,'k','edgecolor','k','FaceAlpha',.5);hold on;
end

plot3(Model.Source(:,1),Model.Source(:,2),Model.Source(:,3),'or','markerfacecolor','r','markersize',15);hold on;
plot3(Model.Reciever(:,1),Model.Reciever(:,2),Model.Reciever(:,3),'^k','markerfacecolor','k','markersize',15);hold on;

xlabel('X');ylabel('Y');zlabel('Z')
set(gca,'zdir','reverse');
drawnow;grid on;
% axis equal;
axis tight;