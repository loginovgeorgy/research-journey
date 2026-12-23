function A_Plot_Model(Model)
Source = Model.Source;
Receiver = Model.Receiver;
Bound = Model.Bound;
figure;
plot3(Receiver(:,1),Receiver(:,2),Receiver(:,3),'^k','markerfacecolor','k');hold on;
plot3(Source(:,1),Source(:,2),Source(:,3),'pr','markerfacecolor','r');hold on;
X = [Receiver(:,1);Source(:,1)];
Y = [Receiver(:,2);Source(:,2)];
xlim = [min(X) max(X) max(X) min(X)];
ylim = [min(Y) min(Y) max(Y) max(Y)];
for k=1:size(Bound,1)
    Z = F_FlatS2(xlim,ylim,Bound(k,:));
    fill3(xlim,ylim,Z,[.5 .5 .5],'edgecolor',[.5 .5 .5],'FaceAlpha',.5);hold on;    
end
if isfield(Model,'Ray')
    for k=1:length(Model.Ray)
       tmp = Model.Ray{k,1};
       plot3(tmp(:,1),tmp(:,2),tmp(:,3),'b');
       tmp = Model.Ray{k,2};
       plot3(tmp(:,1),tmp(:,2),tmp(:,3),'r');
    end
end
axis tight equal;
set(gca,'zdir','reverse');
grid on;
view(30,30);
drawnow;
