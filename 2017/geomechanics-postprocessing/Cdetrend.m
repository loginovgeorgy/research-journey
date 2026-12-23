function varargout = Cdetrend(varargin)
        
        h = waitbar(0,'Please wait...');
        
        varargout = cell(size(varargin));
        try
            for j = 1:length(varargin)
                data = varargin{j};
                dataOut = zeros(size(data));
                for k = 1 : size(data,2)
                    datatmp = interp1([1 size(data,1)],[data(1,k) data(end,k)],1:size(data,1),'linear');
                    dataOut(:,k) = data(:,k) - datatmp';
                    
                    waitbar(((j-1)*size(data,2) + k) / size(data,2)/length(varargin));
                end
                varargout{j} = dataOut;
            end
            
        catch err
            errordlg(err.message)
        end
        delete(h);
        
        
    end