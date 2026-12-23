function varargout = PropertiesGet(varargin)
if isempty(findobj('Tag',['figure' '_' 'Filter']))
    warning('no Properties to get')
    return
end
Properties = get(findobj('Tag',['figure' '_' 'Filter']),'UserData');
if isempty(varargin)
    varargout{1} = Properties;
    return;
end

varargout = cell(size(varargin));
for k = 1:length(varargin)
    if ~ischar(varargin{k})
        warning('wrong input')
        varargout = {};
        return;
    end
    if ~isfield(Properties,varargin{k})
        warning('wrong field name')
        varargout = {};
        return;
    end
    
    varargout{k} = Properties.(varargin{k});
end