function plot_result3d(sou,rec,T,R,horizon,type)


for H = 1:length(T)
    subplot(211)
    time = (T{H});
    ray = R{H};
    hl = plot(rec(:,1),time,'*b');hold on
    colorb = get(hl,'color');
    xlabel('X, m')
    ylabel('Time, s')
%     colorb = [1 0 0];
    subplot(212)
    plot3(sou(:,1),sou(:,2),sou(:,3),...
        'pr','markerfacecolor','r',...
        'markersize',10);hold on;
    plot3(rec(:,1),rec(:,2),rec(:,3),'^k',...
        'markerfacecolor','k',...
        'markersize',10);hold on;
    % mesh(X,Y,Z,'edgecolor','k','facecolor','b');
    color = [0 0 0;0 0 .8];
    for k = 1:size(rec,1)
        curray = ray{k};
        for l = 1:length(curray)-1
            j = type(l);
            plot3(curray(l:(l+1),1),curray(l:(l+1),2),curray(l:(l+1),3),...
                'color', color(j,:),...
                'linewidth',.5);
        end
        
    end
%     fz = ['fz' num2str(H)];
%     Z = eval(['fz' num2str(H) '(X,Y);']);
    mesh(horizon(H).X,...
        horizon(H).Y,...
        horizon(H).Z,...
        'edgecolor',colorb,'facecolor','b');
    set(gca,'XMinorTick','off', 'YGrid','off')
    xlabel('X, m')
    ylabel('Y, m')
    zlabel('Z, m')
    view(0,0)
end

axis equal
axis tight;

h1 = plot3(sou(:,1),sou(:,2),sou(:,3),...
    'pr','markerfacecolor','r',...
    'markersize',10);hold on;
h2 = plot3(rec(:,1),rec(:,2),rec(:,3),'^k',...
    'markerfacecolor','k',...
    'markersize',10);hold on;
legend([h1,h2], 'Источник','Приемник','location','best')
grid on
set(gcf,'color',[1 1 1])

subplot(211)
axis tight;
end