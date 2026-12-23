function MA_Chirplet2play
C=1;
t=linspace(0,1,1024);
delete(findobj('tag','Figure_MA_Chirplet2play'));
figure('tag','Figure_MA_Chirplet2play','color',[1 1 1]);
Axes0=axes('Parent',findobj('tag','Figure_MA_Chirplet2play'),...
    'tag','Axes_MA_Chirplet2play',...
    'units','normalized',...
    'position',[0.2 .15 0.85 0.75],'xlim',[min(t) max(t)],'ylim',[-1 1],...
    'nextplot','add');

% Min=[0; -1; 0; 0;0;0];
% Max=[.3; 1; 1; 2*pi; 2*pi; 2*pi];

Min=[0; -100; 0; 0;0;0];
Max=[1000; 1000; 1000; 1000; 1000; 1000];

% Value=[0.01, 0, 0, 0.5, 0, 0];

Value=[10, .6, 5, 10, 5, 0];
Tag={'alpha','betta','tau','f','gamma','theta'};
Text={char(945),char(946),char(964),'f',char(947),char(952)};
N=length(Min);
dh=1/(N+1);
for k=1:N
uicontrol('Parent',findobj('tag','Figure_MA_Chirplet2play'),...
    'Style','Slider',...
    'Min',Min(k),'Max',Max(k),'Value',Value(k),...
    'units','normalized',...
    'Position', [.02 (N-k+1)*dh-.05 .2 .05],...
    'Callback', {@getPset,'slider',k},...
    'Tag',['slider_' Tag{k}]);
uicontrol('Parent',findobj('tag','Figure_MA_Chirplet2play'),...
    'Style','Edit',...
    'string',num2str(Value(k)),...
    'units','normalized',...
    'Position', [.22 (N-k+1)*dh-.05 .06 .05],...
    'Callback',{@getPset,'edit',k},...
    'Tag',['edit_' Tag{k}]);
uicontrol('Parent',findobj('tag','Figure_MA_Chirplet2play'),...
    'Style','Text',...
    'string',Text{k},...
    'FontSize',15,...
    'units','normalized',...
    'Position', [.02 (N-k+1)*dh+.05/2 .22 .05],...
    'Callback','',...
    'Tag',['text_' Tag{k}],...
    'backgroundcolor',[1 1 1]);
end
plot(Axes0,t,nan(size(t)),'k','Tag','Plot_Ap');
plot(Axes0,t,nan(size(t)),'r','Tag','Plot_Ep');
box(Axes0,'on');
grid(Axes0,'on');
axis square;
getPset;
    function getPset(varargin)
        if isempty(varargin)
            tmp=Value;
        else
            ind=varargin{4};
            switch varargin{3}
                case 'edit'
                    dig=str2double(get(varargin{1},'string'));
                    if isnan(dig)
                        dig=Value(ind);
                        set(varargin{1},'string',num2str(dig));
                    end
                    if dig<Min(ind);dig=Min(ind);elseif dig>Max(ind);dig=Max(dig);end
                    set(findobj('tag',['slider_' Tag{ind}]),'value',dig);
                case 'slider'
                    set(findobj('tag',['edit_' Tag{ind}]),'string',num2str(get(varargin{1},'value')));
            end
        tmp=zeros(N,1);
        for jj=1:N
            tmp(jj)=get(findobj('tag',['slider_' Tag{jj}]),'Value');
        end
        end
        % tmp=[0.01,0,0,0.5,0,0]; %a
        % tmp=[0.01,0,0,0.5,0,pi/4]; %b
        % tmp=[0.0025,0,0,0.5,0,0]; %c
%         tmp=[0.0025,0.8,0,0.5,0,0]; %d
        % tmp=[0.0025,0.8,0,0.5,0.015,0]; %e
        alpha=tmp(1);
        beta=tmp(2);
        tau=tmp(3);
        f=tmp(4);
        gamma=tmp(5);
        theta=tmp(6);
        
        Ep=exp(-alpha*(1-beta*tanh( C*(t-tau) )).*((t-tau).^2));
        Fp=cos(f*(t-tau)+gamma*(t-tau).^2+theta);
        Ap=Ep.*Fp;
        set(findobj('Tag','Plot_Ap'),'YData',Ap);
        set(findobj('Tag','Plot_Ep'),'YData',Ep);
    end

end