function times_int = int_travel_times(times_double, dt, varargin)
n_arg = 2;
shift = 1;
if nargin > n_arg
    for i = 1:nargin-n_arg
        if isnumeric(varargin{i})
            if isscalar(varargin{i})
                shift = (varargin{i});
            end
        end
    end
end

min_time = min(times_double, [], 1);
min_time = reshape(min_time(:), 1, []);
times_double = times_double - repmat(min_time, size(times_double,1), 1);
times_int = round(times_double / dt) + shift;

end