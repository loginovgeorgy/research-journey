function A_PlotModel(Model)
figure('color',[1 1 1]);

plot(Model.Receiver(:,1),Model.Receiver(:,2),'^k');hold on;
plot(Model.Source(:,1),Model.Source(:,2),'pr');hold on;

for jr = 1:size(Model.Ray,1)
    tmp = Model.Ray{jr};
    plot(tmp(:,1),tmp(:,2),'k');  
end

for jb = 1:size(Model.Bound,1)
    z = F_FlatLine([0 100],Model.Bound(jb,:));
    plot([0 100],z,'b');hold on;
end
set(gca,'ydir','reverse')
