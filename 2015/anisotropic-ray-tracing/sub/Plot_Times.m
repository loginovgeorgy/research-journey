function Plot_Times(Model)
if isempty(findobj('tag','Figure_Model'))
    Plot_Model(Model);
else
    set(0,'currentfigure',findobj('tag','Figure_Model'));
end
subplot(2,5,[4,5,9,10]);
hold on;
[TimeP,TimeSH,TimeSV]=F_GetTimes(Model);
color=[0 0 .8;.8 0 0;0 0 0];
plot(TimeP(:,1),TimeP(:,2),'color',color(1,:));
plot(TimeSH(:,1),TimeSH(:,2),'color',color(3,:));
if strcmp(Model.key,'ANI')
    plot(TimeSV(:,1),TimeSV(:,2),'color',color(2,:));
end
grid on;
end