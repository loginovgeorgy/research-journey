function [xq, yq, vq] = prepare_grid(x,y,v, varargin)
n = 100;
if nargin > 3
    if isnumeric(varargin{1})
        if isscalar(varargin{1})
            n = varargin{1};
        end
    end
end

[xq, yq] = ndgrid(...
    linspace(min(x), max(x), n),...
    linspace(min(y), max(y), n));

vq = griddata(x(:),y(:),v(:)/max(abs(v(:))),xq,yq);
end