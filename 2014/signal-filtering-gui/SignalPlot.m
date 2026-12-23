function SignalPlot(YData)

Axes = 'Signal';
Type = 'Signal';
ylim = [-1 1];

XData = PropertiesGet('XData');
% Signal_Func = PropertiesGet('Signal_Func'); 
% 
% YData = Signal_Func(XData,PropertiesGet('SignalParameters'));

YData = YData/max(abs(YData(:)));

% if isempty(findobj('Parent',findobj('Tag',['axes' '_' Axes]),'Tag',['line' '_' Type]))
%     
%     switch Type
%         case 'Signal'
%             color = [0 0 0];
%         case 'SignalFiltered'
%             color = [0 0 .8];
%     end
% 
%     line('Parent',findobj('Tag',['axes' '_' Axes]),...
%     'XData',XData,...
%     'YData',YData,...
%     'color',color,...
%     'Tag',['line' '_' Type]);
% else
%     set(findobj('Parent',findobj('Tag',['axes' '_' Axes]),...
%         'Tag',['line' '_' Type]),'XData',XData,'YData',YData)

    set(findobj('Tag',['line' '_' Type]),'XData',XData,'YData',YData)
% end

% set(findobj('Tag',['axes' '_' Axes]),'xlim',[XData(1) XData(end)],'ylim',ylim)
end
