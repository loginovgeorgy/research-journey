function C_WindowButtonMotionFcn(src,~)
CurrentObject = get(src,'CurrentObject');
if isempty(CurrentObject)
    return;
end

switch get(CurrentObject,'type')
    case 'uicontrol'
        switch get(CurrentObject,'Style')
            case 'slider'
                CurrentObjectTag = strsplit(get(CurrentObject,'tag'),'_');
                set(findobj('Tag',['figure' '_' 'Filter']),'CurrentObject',CurrentObject);
                txtObj = findobj('Tag',['uicontrol' '_' 'text' '_' CurrentObjectTag{3}]);
                set(txtObj,'string',[CurrentObjectTag{3} ' ' num2str(get(CurrentObject,'value'))]);
                
                ind = get(CurrentObject,'UserData');
                
                SignalParameters = PropertiesGet('SignalParameters');
                
                SignalParameters(ind) = get(CurrentObject,'value');
                PropertiesSet('SignalParameters',SignalParameters);
                
                YData = SignalCalculate();
                SignalPlot(YData);
                ZDataHalf = SpectraCalculate(YData);
               SpectraPlot(ZDataHalf)
%                 SignalPlot(YData,'Signal','Signal');
        end
    case 'line'
        Tag = strsplit(get(get(src,'CurrentObject'),'Tag'),'_');
        if strcmp([Tag{1} '_' Tag{2} '_'],['line' '_' 'Filter' '_'])
            C_ButtonDownFcn(get(src,'CurrentObject'),[]);
        end
        
    otherwise
    return
end
end % of function C_WindowButtonMotionFcn
