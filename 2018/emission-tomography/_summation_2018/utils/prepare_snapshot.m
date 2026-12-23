function snapshot = prepare_snapshot(stack, varargin)
n_arg = 1;
type = 'max';
all_types = {'max', 'mean', 'std', 'sum', 'none'};
if nargin > n_arg
    for i = 1:nargin-n_arg
        if ischar(varargin{i})
            if any(ismember(all_types, varargin{i}))
                type = varargin{i};
            end
        end
    end
end

stack = abs(stack);
switch type
    case 'max'
        snapshot = stack / max(stack(:));
    case 'mean'
        snapshot = stack / mean(stack(:));
    case 'std'
        snapshot = stack / std(stack(:));
    case 'scale'
        mu = mean(stack(:));
        sg = std(stack(:));
        snapshot = (stack - mu) / sg;
    otherwise
        snapshot = stack;
        return
end
end