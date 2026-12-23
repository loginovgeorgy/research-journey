function PropertiesSet(varargin)
if isempty(findobj('Tag',['figure' '_' 'Filter']))
    warning('no Properties to set')
    return
end
if length(varargin) == 1
    if isstruct(varargin{1})
        set(findobj('Tag',['figure' '_' 'Filter']),'UserData',varargin{1});
    else
        warning('input must be struct')
    end
    return;
end

Properties = get(findobj('Tag',['figure' '_' 'Filter']),'UserData');

DefaultFileds = fieldnames(Properties);

CurFields = varargin(1:2:end);
wgongs = find(~ismember(CurFields,DefaultFileds));
if ~isempty(wgongs)
    for k = 1:length(wgongs)
        warning(['No Field' CurFields{wgongs(k)}])
    end
    return;
end

CurVars = varargin(2:2:end);
for k = 1:length(CurFields)
    Properties.(CurFields{k}) = CurVars{k};
end
set(findobj('Tag',['figure' '_' 'Filter']),'UserData',Properties);
end