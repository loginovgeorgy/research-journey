function D = F_Detection(S,type,var,varargin)

switch type
    case 'STALTA'
        switch length(varargin)
            case 1
                disp('Not enougth input variables. Set standard');
                ns = round(varargin{1});
                nl=4*ns;
                beta=.02;
                ns2 = ns;
            case 2
                disp('Not enougth input variables. Set standard');
                ns = round(varargin{1});
                nl=round(varargin{2});
                beta=.02;
                ns2 = ns;
            case 3
                ns = round(varargin{1});
                nl = round(varargin{2});
                beta = (varargin{3});
                ns2 = ns;
            case 4
                ns = round(varargin{1});
                nl = round(varargin{2});
                beta = (varargin{3});
                ns2 = round(varargin{4});
            otherwise
                disp('Not enougth input variables. Set standard');
                D=nan(size(S));
                return;
                
        end
        E=filter(ones(ns,1)/ns,1,S.^2)./(filter(ones(nl,1)/nl,1,S.^2)+beta);
        E(1:nl+1)=0;
        
        if strcmp(var,'no')
            D = abs(diff((E)));
        elseif strcmp(var,'yes')
            D = F_EPS(E,ns2);
        end
        
    case 'MER'
        switch length(varargin)
            case 0
                disp('Not enougth input variables. Set standard');
                D=nan(size(S));
                return;
            case 1
                ns = round(varargin{1});
                beta=.02;
            case 2
                ns = round(varargin{1});
                beta=(varargin{2});
            otherwise
                ns = round(varargin{1});
                beta=(varargin{2});
        end
        if(iscolumn(S))
            S=S';
        end
        E=filter(ones(ns,1)/ns,1,S.^2)./...
            (circshift((filter(ones(ns,1)/ns,1,S.^2)'+beta),ns)');
        E(1:ns+1)=0;E(end-ns:end)=0;
        D = (abs(S).*E).^3;
    case 'EM'
        switch length(varargin)
            case 1
%                 disp('Not enougth input variables. Set standard');
                ns = round(varargin{1});
            case 2
            case 3
            case 4
            otherwise
                disp('Not enougth input variables. Set standard');
                return;
                
        end
        E=log10(abs(S(1:end-1)).*filter(ones(ns,1)/ns,1,abs(diff(S))));
        D=F_EPS(E,ns);
end


end