function C_WindowButtonDownFcn(src,~)
% ['C_WindowButtonDownFcn' num2str(rand)]
set(0,'CurrentFigure',src);

CurrentObject = get(src,'CurrentObject');
if isempty(CurrentObject)
    return;
end

switch get(CurrentObject,'Type')
    case 'axes'
        set(src,'CurrentAxes',CurrentObject);
    case {'line';'image';'patch'}
        CurrentAxes = get(CurrentObject,'Parent');
        set(src,'CurrentAxes',CurrentAxes);
    otherwise
        return;
end

% CurrentObjectTag = strsplit(get(CurrentObject,'Tag'),'_');
% 
% switch CurrentObjectTag{2}
%     case 'Filter'
%         Parent = get(src,'Parent');
%         CurrentPoint = get(Parent,'CurrentPoint');
%         fn = PropertiesGet('fn');
%         dw = PropertiesGet('dw');
%         xfp = PropertiesGet('xfp');
%         FilterType = CurrentObjectTag{3};
%         bI = str2double(CurrentObjectTag{4});
%         switch FilterType
%             case 'BandPass'
%                 switch bI
%                     case 1
%                         b1 = dw;
%                         b2 = xfp(2)-dw;
%                         
%                     case {2;3}
%                         b1 = xfp(str2double(CurrentObjectTag{4})-1)+dw;
%                         b2 = xfp(str2double(CurrentObjectTag{4})+1)-dw;
%                         
%                     case 4
%                         b1 = xfp(3)+dw;
%                         b2 = fn-dw;
%                         
%                 end
%                 
%             case {'LowPass';'HighPass'}
%                 switch bI
%                     case 1
%                         b1 = dw;
%                         b2 = xfp(2)-dw;
%                         
%                     case 2
%                         b1 = xfp(1)+dw;
%                         b2 = fn-dw;
%                         
%                 end
%                 
%                 
%         end
%         if CurrentPoint(1,1) > b1 && ...
%                 CurrentPoint(1,1) < b2
%             
%             xfp(bI) = CurrentPoint(1,1);
%             PropertiesSet('xfp',xfp);
%             
%             [FilterFull,FilterRightHalf] = BuildFilter(FilterType,xfp,[],dw);
%             PropertiesSet('FilterFull',FilterFull);
%             
%             set(src,'XData',CurrentPoint(1,1)*[1 1]);
%             set(findobj('Tag',['line' '_' 'FilterFull']),'YData',FilterRightHalf);
%             
%             FiltSignal;
%         end
%         
%         
end % of function C_WindowButtonDownFcn