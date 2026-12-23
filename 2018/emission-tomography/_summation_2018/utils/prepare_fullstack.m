function fullstack = prepare_fullstack(stack, varargin)
n_arg = 1;
window = 1;
is_abs = true;
type = 'max';
all_types = {'max', 'mean', 'std', 'sum'};
if nargin > n_arg
    for i = 1:nargin-n_arg
        if isnumeric(varargin{i})
            if isscalar(varargin{i})
                window = (varargin{i});
            end
        elseif ischar(varargin{i})
            if any(ismember(all_types, varargin{i}))
                type = varargin{i};
            end
        end
    end
end
if is_abs
    stack = abs(stack);
end
fullstack = moving_average(stack, window);
% fullstack = detrend(fullstack, 'constant');
switch type
    case 'max'
        fullstack = max(abs(fullstack), [],2);
    case 'mean'
        fullstack = mean(fullstack, 2);
    case 'std'
        if any(size(fullstack) == 1)
            fullstack = stack;
        else
            fullstack = abs(std(fullstack, [],2));
        end
    case 'sum'
        fullstack = abs(sum(fullstack, 2));
    otherwise
        return
end
end
