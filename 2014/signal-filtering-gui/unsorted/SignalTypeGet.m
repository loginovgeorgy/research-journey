function SignalType = SignalTypeGet()

Obj = findobj('Tag',['uicontrol' '_' 'popupmenu' '_' 'SignalType']);

SignalTypeValue = get(Obj,'Value');
SignalTypeString = get(Obj,'String');

SignalType = SignalTypeString{SignalTypeValue};

end % of function SignalTypeGet