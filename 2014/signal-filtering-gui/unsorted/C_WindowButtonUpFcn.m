function C_WindowButtonUpFcn(src,~)
CurrentObject = get(src,'CurrentObject');
if isempty(CurrentObject)
    return;
end

switch get(CurrentObject,'type')
    case 'uicontrol'
        switch get(CurrentObject,'Style')
            case 'slider'
                set(src,'CurrentObject',[])
                return;
        end
end


% set(src,'CurrentObject',[])
end