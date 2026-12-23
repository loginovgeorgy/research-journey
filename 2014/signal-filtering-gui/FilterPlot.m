function FilterPlot(FilterParameters,FilterType,Axes)

ylim = get(findobj('Tag',['axes' '_' Axes]),'ylim');

for k = 1:length(FilterParameters)
    if isempty(findobj('Parent',findobj('Tag',['axes' '_' Axes]),...
            'Tag',['line' '_' 'Filter' '_' FilterType '_' num2str(k)]))
        
        line('Parent',findobj('Tag',['axes' '_' Axes]),...
            'XData',FilterParameters(k)*[1 1],...
            'YData',ylim,...
            'color',[.8 0 0],...
            'ButtonDownFcn','',...@C_ButtonDownFcn
            'Tag',['line' '_' 'Filter' '_' FilterType '_' num2str(k)]);
    else
        set(findobj('Tag',['line' '_' 'Filter' '_' FilterType '_' num2str(k)]),...
            'XData',FilterParameters(k)*[1 1])
    end
end

end % of Filtering