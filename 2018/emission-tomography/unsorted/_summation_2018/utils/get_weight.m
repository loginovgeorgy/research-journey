function w = get_weight(a, varargin)
n_arg = 1;
type = 'iso';
is_sign = true;
lambda = .2;
if nargin > n_arg
    for i = 1:nargin-n_arg
        if isnumeric(varargin{i})
            if isscalar(varargin{i})
                if islogical(varargin{i})
                    is_sign = (varargin{i});
                else
                    lambda = abs(varargin{i});
                end
            end
            
        else
            if any(ismember({'iso', 'dc', 'clvd'}, varargin{i}))
                type = (varargin{i});
            end
        end
    end
end

switch type
    case 'iso'
        w = ones(size(a));
        return
    otherwise
        a = a/max(abs(a(:)));
        ind = abs(a) < lambda;
        if is_sign
            a = sign(a);
        end
        w = 1./a;
        w(ind) = 0;
        
end
end