function  SpectraPlot(ZData)

Type = 'Spectra';

nw = PropertiesGet('nw');
dw = PropertiesGet('dw');
XData = ((1:nw)-1)*dw;

AYData = abs(ZData)/max(abs(ZData(:)));
set(findobj('Tag',['line' '_' Type]),'XData',XData,'YData',AYData)

Type = 'Phase';
TYData = angle(ZData);
TYData = TYData/max(abs(TYData(:)));
set(findobj('Tag',['line' '_' Type]),'XData',XData,'YData',TYData)

end % of function Spectra