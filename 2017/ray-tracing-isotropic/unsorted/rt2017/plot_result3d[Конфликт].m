function plot_result3d(sou,rec,T,R,horizon,type, tagg)
ax1 = subplot(211);
ax2 = subplot(212);
set([ax1;ax2], 'nextplot', 'add')

set(gcf,'color',[1 1 1],'position',[80         177        1182         801])
set([ax1;ax2], 'fontsize', 15)

h1 = plot3(sou(:,1),sou(:,2),sou(:,3),...
        'pr','markerfacecolor','r',...
        'markersize',10,...
        'parent', ax2);hold on;
h2 = plot3(rec(:,1),rec(:,2),rec(:,3),'^k',...
        'markerfacecolor','k',...
        'markersize',10,...
        'parent', ax2);hold on;

    legend(ax2, [h1,h2], 'Источник','Приемник','location','best')

   set([ax1;ax2],'xlim',[rec(1,1) rec(end,1)]);
for H = 1:length(T)
    
    time = (T{H});
    ray = R{H};
    hl = plot(rec(:,1),time, 'parent', ax1);hold on
    colorb = get(hl,'color');
    xlabel(ax1, 'X, m')
    ylabel(ax1,'Time, s')
%     colorb = [1 0 0];

    % mesh(X,Y,Z,'edgecolor','k','facecolor','b');
    color = [0 0 0;0 0 .8];
    for k = 1:size(rec,1)
        curray = ray{k};
        for l = 1:length(curray)-1
            j = type(l);
            plot3(curray(l:(l+1),1),curray(l:(l+1),2),curray(l:(l+1),3),...
                'color', color(j,:),...
                'linewidth',.5,...
        'parent', ax2);
        end
        
    end

    mesh(horizon(H).X,...
        horizon(H).Y,...
        horizon(H).Z,...
        'edgecolor',colorb,'facecolor','b',...
        'parent', ax2);
    set(ax2,'XMinorTick','off', 'YGrid','off')
    
    xtick = get(ax2,'xtick');
    ytick = get(ax2,'ytick');

    set(ax2,'xticklabel',cellstr(sprintf('%.f\n',xtick)),...
        'yticklabel',cellstr(sprintf('%.f\n',ytick)));
    
    xlabel(ax2,'X, m')
    ylabel(ax2,'Y, m')
    zlabel(ax2,'Z, m')
    view(ax2,4,8)
    
    f = getframe(gcf);
    file_name = [tagg sprintf('_horizon_%02.f',H) '.jpg'];
    imwrite(f.cdata,file_name)
end
end