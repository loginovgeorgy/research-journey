function YData = SignalCalculate()

XData = PropertiesGet('XData');
Signal_Func = PropertiesGet('Signal_Func'); 

YData = Signal_Func(XData,PropertiesGet('SignalParameters'));
end







