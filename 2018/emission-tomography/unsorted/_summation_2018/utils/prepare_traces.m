function traces = prepare_traces(traces, dt, varargin)
n_arg = 2;
is_detrend = true;
filter_bp = [0 15 50 100];
is_filt = true;
if nargin > n_arg
    for i = 1:nargin-n_arg
        if isnumeric(varargin{i})
            if isscalar(varargin{i})
                is_detrend = logical(varargin{i});
            end
            if length(varargin{i}) == 4
                filter_bp = varargin{i};
                is_filt = true;
            end
        end
    end
end
if is_detrend
    traces = detrend(traces, 'constant');
end
if is_filt
    traces = FiltSignal(traces, dt,filter_bp);
end
end