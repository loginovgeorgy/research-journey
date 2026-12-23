function Plot_Rays(Model)
if isempty(findobj('tag','Figure_Model'))
    Plot_Model(Model);
else
    set(0,'currentfigure',findobj('tag','Figure_Model'));
end
% if strcmp(Model.key,'ANI')
%     Q=3;
%     color=[0 0 .8;.8 0 0;0 0 0];
% else
%     Q=2;
%     color=[0 0 .8;0 0 0];
% end
Q=1;
color=[0 0 .8;0 0 0];
for i_s=1:(size(Model.Source,1)*size(Model.Reciever,1))
    for iwave=1:Q
        temp=cell2mat(Model.Ray(i_s,iwave));
        plot3(temp(:,1),temp(:,2),temp(:,3),'color',color(iwave,:));hold on;
    end
end
end