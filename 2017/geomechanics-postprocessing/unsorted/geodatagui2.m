%%% read geomodeling mat data;
function aaa
close all
% GeneralPath  = 'data';
GeneralPath  = 'data';
% GeneralPath  = 'data';
FilePath = struct2cell(dir(fullfile(GeneralPath,'*.mat')))';


tmpFilesList = cellfun(@(x) strsplit(x,'___'),FilePath(:,1),'uni',false);
tmpFilesList = reshape([tmpFilesList{:}],3,[])';
indx = ismember(tmpFilesList(:,3),'Radius_100.mat');
tmpFilesList = tmpFilesList(indx,:);
FilePath = FilePath(indx,:);

NumberFiles = length(FilePath);
if exist('CurrentFileNumber.mat','file')
    CurrentFileNumber = load(('CurrentFileNumber.mat'));
    CurrentFileNumber = CurrentFileNumber.tmp;
else
    CurrentFileNumber = 1;
end


RadInterval = [1:60 120:180];
DefaultSmoothing = 10;
DefaultWindow = 50;

% % delete(findall(0,'tag','figure1'))
% % Fig = open('ModelGUI.fig');
% % set(0,'currentfigure',Fig)
% % drawnow;
% %
% % Ax2 = findobj(Fig,'tag','Traces');
% % Ax1 = findobj(Fig,'tag','Traces');
% % Ax3 = findobj(Fig,'tag','RadiationPattern');
% % Ax4 = findobj(Fig,'tag','Hodogram');
% % Ax5 = findobj(Fig,'tag','Survay');
% %
% % H5 = findobj(Fig,'tag','Check_ApplyDetrend');
% % H3 = findobj(Fig,'tag','Report');
% % H4 = findobj(Fig,'tag','Inversion');
% % tmpr = load('Report.mat');
% % fields = get(H3,'columnname');
% % celldata = table2cell(tmpr.Report(:,fields(1:9)));
% % set(H3,'data',celldata)
screensize = get(0,'screensize');
P0 = screensize(3:4)*.8;
Fig = figure('Units','Pixels','Position',[(screensize(3:4)-P0)/2 P0]);
AxP = [(P0(1)-40)/4 P0(2)-150];
Ax1 = axes('Units','Pixels','Position',[40+0*AxP(1) 100 AxP],'tag','P','ygrid','on');
Ax2 = axes('Units','Pixels','Position',[50+1*AxP(1) 100 AxP],'ytick',[],'tag','S','ygrid','on');
Ax3 = axes('Units','Pixels','Position',[100+2*AxP(1) 100 AxP(2)/2-50 AxP(2)/2-50],'tag','RadPat','ygrid','on','xgrid','on','nextplot','add');
Ax4 = axes('Units','Pixels','Position',[100+2*AxP(1) 100+AxP(2)/2 AxP(2)/2-50 AxP(2)/2-50],'tag','Hod','ygrid','on','xgrid','on');
% global UXYp UXYs T0 Model RR TT XX YY v1 v2 dt normK Tp Ts R Rec


H = uicontrol('style','text','tag','VpVs','units','pixels','position',[1 5 P0(1)/3 30],'fontsize',15,'fontweight','bold');

H1 = uicontrol('style','text','tag','modeltitle','units','pixels','position',[200 1 P0(1)-200 40],'fontsize',12,'fontweight','bold');
H2 = uicontrol('style','pushbutton','string','inversion',...
    'tag','inversion','units','pixels','position',[1 10 100 20],'fontsize',15,'fontweight','bold',...
    'CAllback',@Inversion);
H3 = uitable('units','pixels','position',[(100+2*AxP(1)+AxP(2)/2) 100 P0(1)-(100+2*AxP(1)+AxP(2)/2) AxP(2)],'Data',...
    tmpFilesList,'cellselectioncallback',@cellselectioncallback);

H4 = uicontrol('style','edit','string',num2str(DefaultSmoothing),...
    'tag','inversion','units','pixels','position',[1 30 100 20],'fontsize',15,'fontweight','bold',...
    'CAllback',@CDefaultSmoothing);
H5 = uicontrol('style','checkbox','value',0,'string','Detrend',...
    'tag','Detrend','units','pixels','position',[100 10 100 20],...
    'CAllback',@DetrendApply);

set([Ax1;Ax2;Ax3;Ax4;H;H1;H2;H3;H4;H5],'Units','Normalized')
set(H4,'CAllback',@CDefaultSmoothing);
set(H3,'cellselectioncallback',@cellselectioncallback);
set(Fig,'WindowButtonUpFcn',[]);
set(Fig,'KeyPressFcn',@C_KeyPressFcn)
% H = openfig('geodata.fig');
% Ax1 = findobj(H,'type','Axes','tag','P');
% Ax2 = findobj(H,'type','Axes','tag','S');
% Ax5 = findobj(H,'type','Axes','tag','RadPat');

% VariableNames = {'Filename','Release','CrackType','PressureType','RockType','RockName','MediaType','Radius',...
%     'TimeVp1','TimeVp2','TimeVp3','TimeVs1','TimeVp2','TimeVs3',...
%     'MaxAmplitude','MaxAmplitudeVp','MaxAmplitudeVs',...
%     'Vp0','Vs0','Vp0/Vs0','tVs/tVp','VpI/VsI',...
%     'M11','M12','M22','Miso','Mdc','eigMax','eigMin','Angle','eigVector'};

global CurModel
loaddata();

    function loaddata()
        CurrentFileName = fullfile(GeneralPath,FilePath{CurrentFileNumber,1});
        tmp = load(CurrentFileName);
        CurModel = tmp.Model;
        
%         CurModel.URpr = SignalFilt(CurModel.UR,'BandPass',[0 1 10 20],CurModel.dt);
%         CurModel.UTpr = SignalFilt(CurModel.UT,'BandPass',[0 1 10 20],CurModel.dt);
%         
        if ~any(isfield(CurModel,{'UX','UY','Time','Receiver'}))
            errordlg('no data','modal');
            return;
        end
        
        if isfield(CurModel,'Detrend')
            set(H5,'value',CurModel.Detrend)
        end
        
%         CurModel.TimeVp = [1 50 100]*CurModel.dt;
%         CurModel.TimeVs = [150 200 250]*CurModel.dt;
%         [CurModel.UR,CurModel.UT] = Cdetrend(CurModel.UR,CurModel.UT);

%         Nr = size(CurModel.UR,2);
%         Ns = size(CurModel.UR,1);
%         
%         windowL = reshape((cos(linspace(pi,2*pi,50))+1)/2,[],1);
%         windowR = windowL(end:-1:1);
%         window = [windowL; ones(Ns-2*length(windowL),1); windowR];
%         
% 
%         CurModel.UR = CurModel.UR.*repmat(window(:),1,Nr);
%         CurModel.UT = CurModel.UT.*repmat(window(:),1,Nr);
%         
%         CurModel.UR = SignalFilt(CurModel.UR,'BandPass',[0 .5 20 30],CurModel.dt);
%         CurModel.UT = SignalFilt(CurModel.UT,'BandPass',[0 .5 20 30],CurModel.dt);

        if ~isnan(CurModel.TimeVp(2))
            getTemAmplitude(CurModel.TimeVp(2),DefaultSmoothing,'P')
            getDetrendedAmplitude('P')
        end
        
        if ~isnan(CurModel.TimeVs(2))
            getTemAmplitude(CurModel.TimeVs(2),DefaultSmoothing,'S')
            getDetrendedAmplitude('S')
        end
        
        plotdata(CurModel);
        
        if isfield(CurModel,'Inversion')
            plotInversion(CurModel.Inversion)
        end
        
%         Model = CurModel;
%         save(fullfile(GeneralPath,FilePath{CurrentFileNumber,1}),'Model')
    end

    function plotdata(Model)
        
        PlotFunc = @(x,s,r,jrec) x + repmat(sort(repmat(jrec,1,1)),s,1);
        
        A = 20;
        K = 1;
        
        jrec = 1:8:180;
        
        UR2 = Model.UR(:,jrec);
        UT2 = Model.UT(:,jrec);
        
        Ns = size(UR2,1);
        Nr = size(UR2,2);
        
        Time = Model.Time(1:size(Model.UR,1));
        
        normK = max([max(abs(UR2(:))) max(abs(UT2(:)))]);
        
        if isnan(normK)
            normK = 1;
        end
        
        [UR2,UT2] = Cdetrend(UR2,UT2);
        
        UR2 = UR2./normK;
        UT2 = UT2./normK;
        
        delete(get(Ax1,'Children'))
        delete(get(Ax2,'Children'))
        delete(get(Ax3,'Children'))
        delete(get(Ax4,'Children'))
        
        plot(Ax1,Time,K*PlotFunc(A*UR2,Ns,Nr,jrec),'color',[0 0 .2]);hold on;
        plot(Ax2,Time,K*PlotFunc(A*UT2,Ns,Nr,jrec),'color',[.2 0 .0]);hold on;
        %         plot(Ax2,Time,K*PlotFunc(A*UT2,Ns,Nr,jrec),[.2 0 .0]);hold on;
        
        set(findobj('tag','modeltitle'),'string',...
            sprintf('File %.f of %.f   Crack: %s;   Model: %s',...
            CurrentFileNumber,NumberFiles,Model.Crack,Model.Calculation))
        set(Ax2,'yticklabel',[],'tag','S')
        set([Ax1;Ax2],'ytick',jrec,'ylim',[min(jrec)-1 max(jrec)+1],'xlim',[Time(1) Time(end)],'nextplot','add',...
            'ButtonDownFcn',@CButtonDownFcn,'ygrid','on')
        
        set(Ax1,'tag','P')
        
        title(Ax1,'UR');
        title(Ax2,'UT');
        
        title(Ax3,'Diagram. Blue - P-Wave; Red - S');
        title(Ax4,'Hodogram. Blue - P-Wave; Red - S');
        set(Ax3,'xlim',normK*[-1 1]*.9,'ylim',normK*[-1 1]*.9);
        
        plot(Ax1,CurModel.TimeVp(2)*[1 1],[min(jrec)-1 max(jrec)+1],'color','b','linewidth',2,...
            'tag',['time_' 'P'],'ButtonDownFcn',{@linebdfnc});
        plot(Ax1,CurModel.TimeVp(1)*[1 1],[min(jrec)-1 max(jrec)+1],'color','b','linewidth',2,...
            'linestyle',':',...
            'tag',['windowB_' 'P'],'ButtonDownFcn',{@linebdfnc});
        plot(Ax1,CurModel.TimeVp(3)*[1 1],[min(jrec)-1 max(jrec)+1],'color','b','linewidth',2,...
            'linestyle',':',...
            'tag',['windowA_' 'P'],'ButtonDownFcn',{@linebdfnc});
        
        plot(Ax2,CurModel.TimeVp(2)*[1 1],[min(jrec)-1 max(jrec)+1],'color','b','linewidth',1,...
            'tag',['time_' 'P']);
        plot(Ax2,CurModel.TimeVp(1)*[1 1],[min(jrec)-1 max(jrec)+1],'color','b','linewidth',1,...
            'linestyle',':',...
            'tag',['windowB_' 'P']);
        plot(Ax2,CurModel.TimeVp(3)*[1 1],[min(jrec)-1 max(jrec)+1],'color','b','linewidth',1,...
            'linestyle',':',...
            'tag',['windowA_' 'P']);
        
        plot(Ax2,CurModel.TimeVs(2)*[1 1],[min(jrec)-1 max(jrec)+1],'color','r','linewidth',2,...
            'tag',['time_' 'S'],'ButtonDownFcn',{@linebdfnc});
        plot(Ax2,CurModel.TimeVs(1)*[1 1],[min(jrec)-1 max(jrec)+1],'color','r','linewidth',2,...
            'linestyle',':',...
            'tag',['windowB_' 'S'],'ButtonDownFcn',{@linebdfnc});
        plot(Ax2,CurModel.TimeVs(3)*[1 1],[min(jrec)-1 max(jrec)+1],'color','r','linewidth',2,...
            'linestyle',':',...
            'tag',['windowA_' 'S'],'ButtonDownFcn',{@linebdfnc});
        
        plot(Ax1,CurModel.TimeVs(2)*[1 1],[min(jrec)-1 max(jrec)+1],'color','r','linewidth',1,...
            'tag',['time_' 'S']);
        plot(Ax1,CurModel.TimeVs(1)*[1 1],[min(jrec)-1 max(jrec)+1],'color','r','linewidth',1,...
            'linestyle',':',...
            'tag',['windowB_' 'S']);
        plot(Ax1,CurModel.TimeVs(3)*[1 1],[min(jrec)-1 max(jrec)+1],'color','r','linewidth',1,...
            'linestyle',':',...
            'tag',['windowA_' 'S']);
        
        plot(Ax3,CurModel.RadiationPatternVp(:,1),CurModel.RadiationPatternVp(:,2),...
            'linewidth',2,'color','b','tag',['rad_' 'P']);
        plot(Ax3,CurModel.RadiationPatternVs(:,1),CurModel.RadiationPatternVs(:,2),...
            'linewidth',2,'color','r','tag',['rad_' 'S']);
        axis(Ax3,'tight','equal')
        axis(Ax4,'tight','equal')
        PlotHodogram('P')
        PlotHodogram('S')
%         PlotRadiation('P')
%         PlotRadiation('S')
        
        if exist('Ax5','var')
            delete(get(Ax5,'Children'))
            quiver(Ax5,CurModel.Receiver(jrec,1),CurModel.Receiver(jrec,2),CurModel.v1(jrec,1),CurModel.v1(jrec,2),'b');hold on;
            quiver(Ax5,CurModel.Receiver(jrec,1),CurModel.Receiver(jrec,2),CurModel.v2(jrec,1),CurModel.v2(jrec,2),'r')
            plot(Ax5,[j_fr,j_fr],[k_fr0 k_frkk],'k')
            title(Ax5,'UR UT components scheme');
            axis(Ax5,'tight','equal')
        end
    end

    function PlotPeakTime(tag)
        switch tag
            case 'P'
                T = CurModel.TimeVp(2);
                Window = CurModel.TimeVp([1,3]);
            case 'S'
                T = CurModel.TimeVs(2);
                Window = CurModel.TimeVs([1,3]);
        end
        
        set(findobj('tag',['time_' tag]),'XData',T*[1 1]);
        
        set(findobj('tag',['windowB_' tag]),'XData',Window(1)*[1 1]);
        
        set(findobj('tag',['windowA_' tag]),'XData',Window(2)*[1 1]);
        
    end

    function PlotRadiation(tag)
        
        switch tag
            case 'P'
                R = CurModel.RadiationPatternVp;
            case 'S'
                R = CurModel.RadiationPatternVs;
        end
        D = [CurModel.RadiationPatternVp, CurModel.RadiationPatternVs];
        %         tmp = 1:size(R,1);
        %         tmp(RadInterval) = [];
        tmp = 82:97;
        %         tmp = 90;
        R(tmp,:) = nan;
        D(tmp,:) = [];
        set(findobj('tag',['rad_' tag]),'XData',R(:,1),'YData',R(:,2));
        
%         Hxx = get(gca,'XData');
%                 Hyy = get(gca,'yData');
%                 save('tmp_RP_3','R','Hxx','Hyy')
%         save
%         %         set(Ax5,'nextplot','add','ylim',[-normK normK],'xlim',[-normK normK])
%         %         axis(Ax5,'tight','square')
%         KRad = max(abs(D(:)));
%         if isnan(KRad)
%             KRad = 1;
%         end
%         axis(Ax3,'tight','equal')
%         set(Ax3,'xlim',KRad*[-1 1],'ylim',KRad*[-1 1]);

    end

    function PlotHodogram(tag)
        switch tag
            case 'P'
                R = CurModel.HodogramVp;
                color = 'b';
                v1 = CurModel.v1;
            case 'S'
                R = CurModel.HodogramVs;
                color = 'r';
                v1 = .7*CurModel.v1;
        end
        
        delete(findobj('tag',['Hod_' tag]));
        
        datmax = max(abs([CurModel.HodogramVp(:); CurModel.HodogramVs(:);]));
        if isnan(datmax)
            return;
        end
        ur = 1*R(:,1:size(CurModel.UX,2))/datmax;
        ut = 1*R(:,size(CurModel.UX,2)+(1:size(CurModel.UX,2)))/datmax;
        for k = 1:size(CurModel.UX,2)
            %             tmpux = ux(:,k) - reshape(interp1([1 length(ux(:,k))],[ux(1,k) ux(end,k)],1:length(ux(:,k)),'linear'),[],1);
            %             tmpuy = uy(:,k) - reshape(interp1([1 length(uy(:,k))],[uy(1,k) uy(end,k)],1:length(uy(:,k)),'linear'),[],1);
            ux = ur(:,k)*CurModel.v1(k,1) + ut(:,k)*CurModel.v2(k,1);
            uy = ur(:,k)*CurModel.v1(k,2) + ut(:,k)*CurModel.v2(k,2);
            plot(Ax4,v1(k,1) + ux,v1(k,2) + uy,'color',color,'tag',['Hod_' tag])
        end
        
        %         set(Ax5,'nextplot','add','ylim',[-normK normK],'xlim',[-normK normK])
        axis(Ax4,'tight')
        lim = max(abs([get(Ax4,'xlim') get(Ax4,'ylim')]));
        set(Ax4,'xlim',lim*[-1 1],'ylim',lim*[-1 1])
        % set(Ax6,'xlim',KHod*[-1 1],'ylim',KHod*[-1 1]);
    end

    function getDetrendedAmplitude(tag)
        CurModel.Detrend = get(H5,'value');
        
        switch tag
            case 'P'
                if get(H5,'value')
                    CurModel.HodogramVp = Cdetrend(CurModel.HodogramVp);
                else
                    updateTemAmplitude('P');
                end
                
                tURp = CurModel.HodogramVp(:,1:size(CurModel.UX,2));
                
                dtp = round(abs(CurModel.TimeVp([1 3]) - CurModel.TimeVp(2))/CurModel.dt);
                ints = min([dtp DefaultSmoothing]);
                Smoothing = dtp(1) + (-ints:ints) +1;
%                 if ints == 0
%                     cUR = ((tURp(Smoothing,:)))';
%                 else
                    cUR = max(abs(tURp(Smoothing,:)),[],1)';
%                 end
                
                
                CurModel.AmplitudeVp = cUR;
                CurModel.RadiationPatternVp = [cUR.*CurModel.v1(:,1) cUR.*CurModel.v1(:,2)];
                
            case 'S'
                if get(H5,'value')
                    CurModel.HodogramVs = Cdetrend(CurModel.HodogramVs);
                else
                    updateTemAmplitude('S');
                end
                tUTs = CurModel.HodogramVs(:,size(CurModel.UX,2)+(1:size(CurModel.UX,2)));
 
                dtp = round(abs(CurModel.TimeVs([1 3]) - CurModel.TimeVs(2))/CurModel.dt);
                ints = min([dtp DefaultSmoothing]);
                Smoothing = dtp(1) + (-ints:ints) + 1;
                
%                 if ints == 0
%                     cUR = ((tUTs(Smoothing,:)))';
%                 else
                    cUR = max(abs(tUTs(Smoothing,:)),[],1)';
%                 end
                
                CurModel.AmplitudeVs = cUR;
                CurModel.RadiationPatternVs = [cUR.*CurModel.v1(:,1) cUR.*CurModel.v1(:,2)];
        end
        
        
        
    end

    function getTemAmplitude(cp,ints,tag)
        
        CurModel.Smoothing = -ints:1:ints;
        jcp = round((cp)/CurModel.dt);
        
        switch tag
            case {'P'}
                if isnan(CurModel.TimeVp(2))
                    CurModel.TimeVp(2) = cp;
                    CurModel.TimeVp(1) = cp-DefaultWindow*CurModel.dt;
                    CurModel.TimeVp(3) = cp+DefaultWindow*CurModel.dt;
                else
                    dtp = abs(CurModel.TimeVp([1 3]) - CurModel.TimeVp(2));
                    CurModel.TimeVp(2) = cp;
                    CurModel.TimeVp(1) = cp - dtp(1);
                    CurModel.TimeVp(3) = cp + dtp(2);
                end
                
%                 if ints == 0
%                     cUR = CurModel.UR(jcp,:)';
%                 else
                    cUR = max(abs(CurModel.UR(jcp + CurModel.Smoothing,:)),[],1)';
%                 end
                
                
                jt = round((CurModel.TimeVp)/CurModel.dt);
                CurModel.HodogramVp = [CurModel.UR(jt(1):jt(3),:) CurModel.UT(jt(1):jt(3),:)];
                
                CurModel.AmplitudeVp = cUR;
                CurModel.RadiationPatternVp = [cUR.*CurModel.v1(:,1) cUR.*CurModel.v1(:,2)];
                
                
            case {'S'}
                if isnan(CurModel.TimeVs(2))
                    CurModel.TimeVs(2) = cp;
                    CurModel.TimeVs(1) = cp-DefaultWindow*CurModel.dt;
                    CurModel.TimeVs(3) = cp+DefaultWindow*CurModel.dt;
                else
                    dtp = abs(CurModel.TimeVs([1 3]) - CurModel.TimeVs(2));
                    CurModel.TimeVs(2) = cp;
                    CurModel.TimeVs(1) = cp - dtp(1);
                    CurModel.TimeVs(3) = cp + dtp(2);
                end
                
%                 if ints == 0
%                     cUT = CurModel.UT(jcp,:)';
%                 else
% jcp = 11;
                    cUT = max(abs(CurModel.UT(jcp + CurModel.Smoothing,:)),[],1)';
%                 end
                
                jt = round((CurModel.TimeVs)/CurModel.dt);
%                 jt = [1000, 1020, 1030];
                CurModel.HodogramVs = [CurModel.UR(jt(1):jt(3),:) CurModel.UT(jt(1):jt(3),:)];
                CurModel.AmplitudeVs = cUT;
                CurModel.RadiationPatternVs = [cUT.*CurModel.v1(:,1) cUT.*CurModel.v1(:,2)];
        end
    end

    function updateTemAmplitude(tag)
        
        switch tag
            case {'P'}
                
                if isnan(CurModel.TimeVp(2))
                    return
                end
                jcp = round(CurModel.TimeVp(2)/CurModel.dt);
%                 if all(CurModel.Smoothing==0)
                    cUR = max(abs(CurModel.UR(jcp + CurModel.Smoothing,:)),[],1)';
%                 else
%                     cUR = ((CurModel.UR(jcp + CurModel.Smoothing,:)))';
%                 end
                jt = round(CurModel.TimeVp/CurModel.dt);
                CurModel.HodogramVp = [CurModel.UR(jt(1):jt(3),:) CurModel.UT(jt(1):jt(3),:)];
                
                CurModel.AmplitudeVp = cUR;
                CurModel.RadiationPatternVp = [cUR.*CurModel.v1(:,1) cUR.*CurModel.v1(:,2)];
                
                
            case {'S'}
                
                if isnan(CurModel.TimeVs(2))
                    return
                end
                jcp = round(CurModel.TimeVs(2)/CurModel.dt);
                
%                 if all(CurModel.Smoothing==0)
%                     cUT = CurModel.UT(jcp + CurModel.Smoothing,:)';
%                 else
                    cUT = max(abs(CurModel.UT(jcp + CurModel.Smoothing,:)),[],1)';
%                 end
                jt = round((CurModel.TimeVs)/CurModel.dt);
                CurModel.HodogramVs = [CurModel.UR(jt(1):jt(3),:) CurModel.UT(jt(1):jt(3),:)];
                CurModel.AmplitudeVs = cUT;
                CurModel.RadiationPatternVs = [cUT.*CurModel.v1(:,1) cUT.*CurModel.v1(:,2)];
        end
    end

    function linebdfnc(src,~)
        set(gcf,'WindowButtonMotionFcn',{@MovePeak,src});
    end

    function MovePeak(~,~,src)
        
        cp = get(gca,'currentpoint');
        xlim = get(gca,'xlim');
        switch get(src,'tag')
            case 'windowB_P'
                if cp(1,1)>CurModel.TimeVp(2) || cp(1,1)<0
                    return;
                end
                CurModel.TimeVp(1) = cp(1,1);
                %                 set(gcf,'WindowButtonUpFcn','set(gcf,''WindowButtonMotionFcn'',[]);');
                set(gcf,'WindowButtonUpFcn',{@CWindowButtonUpFcn,'P'});
            case 'windowB_S'
                if cp(1,1)>CurModel.TimeVs(2) || cp(1,1)<0
                    return;
                end
                CurModel.TimeVs(1) = cp(1,1);
                %                 set(gcf,'WindowButtonUpFcn','set(gcf,''WindowButtonMotionFcn'',[]);');
                set(gcf,'WindowButtonUpFcn',{@CWindowButtonUpFcn,'S'});
            case 'windowA_P';
                if cp(1,1)<CurModel.TimeVp(2) || cp(1,1)>xlim(end)
                    return;
                end
                CurModel.TimeVp(3) = cp(1,1);
                %                 set(gcf,'WindowButtonUpFcn','set(gcf,''WindowButtonMotionFcn'',[]);');
                set(gcf,'WindowButtonUpFcn',{@CWindowButtonUpFcn,'P'});
            case {'windowA_S'}
                if cp(1,1)<CurModel.TimeVs(2) || cp(1,1)>xlim(end)
                    return;
                end
                CurModel.TimeVs(3) = cp(1,1);
                %                 set(gcf,'WindowButtonUpFcn','set(gcf,''WindowButtonMotionFcn'',[]);');
                set(gcf,'WindowButtonUpFcn',{@CWindowButtonUpFcn,'S'});
            case 'time_P'
                if cp(1,1)<0|| cp(1,1)>xlim(end)
                    return;
                end
                
                if cp(1,1)<CurModel.TimeVp(1)
                    CurModel.TimeVp(1) = cp(1,1);
                    set(findobj('tag','windowB_P'),'XData',cp(1,1)*[1 1]);
                elseif cp(1,1)>CurModel.TimeVp(3)
                    CurModel.TimeVp(3) = cp(1,1);
                    set(findobj('tag','windowA_P'),'XData',cp(1,1)*[1 1]);
                end
                CurModel.TimeVp(2) = cp(1,1);
                
                getTemAmplitude(cp(1,1),0,'P')
                
                PlotPeakTime('P');
                PlotRadiation('P');
                set(gcf,'WindowButtonUpFcn',{@CWindowButtonUpFcn,'P'});
                
            case 'time_S'
                if cp(1,1)<0|| cp(1,1)>xlim(end)
                    return;
                end
                
                if cp(1,1)<CurModel.TimeVs(1)
                    CurModel.TimeVs(1) = cp(1,1);
                    set(findobj('tag','windowB_S'),'XData',cp(1,1)*[1 1]);
                elseif cp(1,1)>CurModel.TimeVs(3)
                    CurModel.TimeVs(3) = cp(1,1);
                    set(findobj('tag','windowA_S'),'XData',cp(1,1)*[1 1]);
                end
                CurModel.TimeVs(2) = cp(1,1);
                
                getTemAmplitude(cp(1,1),0,'S')
                
                PlotPeakTime('S');
                PlotRadiation('S');
                set(gcf,'WindowButtonUpFcn',{@CWindowButtonUpFcn,'S'});
        end
        
        set(src,'XData',cp(1,1)*[1 1])
        set(findobj('tag','modeltitle'),'string',...
            sprintf('File %.f of %.f   Crack: %s;   Model: %s; \n Vp = %.3f; Vs = %.3f',...
            CurrentFileNumber,NumberFiles,CurModel.Crack,CurModel.Calculation,(CurModel.Radius/100)/((CurModel.TimeVp(2))/1000),...
            (CurModel.Radius/100)/((CurModel.TimeVs(2))/1000)));
    end

    function CButtonDownFcn(src,~)
        
        if ~strcmp(get(src,'type'),'axes')
            return;
        end
        
        cp = get(gca,'currentpoint');
        xlim = get(gca,'xlim');
        
        ctime = cp(1,1);
        if ctime(1,1)<xlim(1) || ctime(1,1)>xlim(2);
            return;
        end
        
        tag = get(gca,'tag');
        getTemAmplitude(ctime,DefaultSmoothing,tag)
        getDetrendedAmplitude(tag)
        
        PlotPeakTime(tag)
        PlotRadiation(tag)
        PlotHodogram(tag)
        
        set(findobj('tag','modeltitle'),'string',...
            sprintf('File %.f of %.f   Crack: %s;   Model: %s; \n Vp = %.3f; Vs = %.3f',...
            CurrentFileNumber,NumberFiles,CurModel.Crack,CurModel.Calculation,CurModel.Radius/(CurModel.TimeVp(2) - CurModel.T0),...
            CurModel.Radius/(CurModel.TimeVs(2) - CurModel.T0)));
        
        Model = CurModel;
        %         CurModel.TimeVs = [nan nan nan];
        save(fullfile(GeneralPath,FilePath{CurrentFileNumber,1}),'Model')
    end

    function CWindowButtonUpFcn(~,~,tag)
        set(gcf,'WindowButtonMotionFcn',[]);
        set(gcf,'WindowButtonUpFcn',[]);
        switch tag
            case 'P'
                cp = CurModel.TimeVp(2);
            case 'S'
                cp = CurModel.TimeVs(2);
        end
        
        %         cp = get(gca,'currentpoint');
        %         xlim = get(gca,'xlim');
        %
        %         ctime = cp(1,1);
        %         if ctime(1,1)<xlim(1) || ctime(1,1)>xlim(2);
        %             return;
        %         end
        
        getTemAmplitude(cp,DefaultSmoothing,tag)
        getDetrendedAmplitude(tag);
        PlotPeakTime(tag)
        PlotRadiation(tag)
        PlotHodogram(tag)
        drawnow
        
        
        Model = CurModel;
        save(fullfile(GeneralPath,FilePath{CurrentFileNumber,1}),'Model')
    end

    function CDefaultSmoothing(src,~)
        DefaultSmoothing = str2double(get(src,'string'));
    end

    function C_KeyPressFcn(~,evt)
        for jc = 1%:NumberFiles
            CurrentFileNumber = jc;
            err = '';
            try
            loaddata
            catch
                err = 'error';
            end
            
%             try
%             Inversion
%             
%             catch
%                 err = 'error';
%             end
            drawnow
        
%         %         tmpr = load('Report');
%         %         Report = (tmpr.Report);
%         CurrentFileNumber = 1;
%                 for jc = 1:NumberFiles
%         
%                     loaddata;
%                     Inversion;
%         
%                     tmpName = tmpFilesList{jc,1};
%                     Report(jc).Filename = FilePath{jc,1};
%                     Report(jc).Release = tmpName(1:10);
%                     Report(jc).CrackType = tmpName(12:end);
%         
%                     tmpName = strsplit(tmpFilesList{jc,2},'_');
%                     Report(jc).PressureType = tmpName{2};
%                     Report(jc).RockType = tmpName{1};
%                     Report(jc).RockName = CurModel.Media.Name;
%                     Report(jc).MediaType = tmpName{3};
%                     Report(jc).Radius = CurModel.Radius;
%                     Report(jc).Time0 = CurModel.Time(1);
%                     Report(jc).TimeVp1 = CurModel.TimeVp(1);
%                     Report(jc).TimeVp2 = CurModel.TimeVp(2);   
%                     Report(jc).TimeVp3 = CurModel.TimeVp(3);
%                     Report(jc).TimeVs1 = CurModel.TimeVs(1);
%                     Report(jc).TimeVs2 = CurModel.TimeVs(2);
%                     Report(jc).TimeVs3 = CurModel.TimeVs(3);
%                     tmpP = CurModel.AmplitudeVp;
%                     tmpP(isnan(tmpP)) = [];
%                     if isempty(tmpP)
%                         tmpP = 0;
%                     end
%                     tmpS = CurModel.AmplitudeVs;
%                     tmpS(isnan(tmpS)) = [];
%                     if isempty(tmpS)
%                         tmpS = 0;
%                     end
%                     Report(jc).MaxAmplitude = max(abs([tmpS(:) tmpP(:)]));
%                     Report(jc).MaxAmplitudeVp = max(abs(tmpP(:)));
%                     Report(jc).MaxAmplitudeVs = max(abs(tmpS(:)));
%                     Report(jc).Vp0 = CurModel.Media.Vp0;
%                     Report(jc).Vs0 = CurModel.Media.Vs0;
%                     Report(jc).Vp0_Vs0 = CurModel.Media.Vp0/CurModel.Media.Vs0;
%                     Report(jc).tVs_tVp = CurModel.TimeVs(2)/CurModel.TimeVp(2);
%                     Report(jc).VpI_VsI = nan;
%                     Report(jc).M11 = nan;
%                     Report(jc).M12 = nan;
%                     Report(jc).M22 = nan;
%                     Report(jc).Miso = nan;
%                     Report(jc).Mdc = nan;
%                     Report(jc).eigMax = nan;
%                     Report(jc).eigMin = nan;
%                     Report(jc).Angle = nan;
%                     Report(jc).eigVector = [nan nan];
%                     if isfield(CurModel,'Inversion')
%                         Report(jc).VpI = CurModel.Inversion.Velocity(1);
%                         Report(jc).VsI = CurModel.Inversion.Velocity(2);
%                         Report(jc).VpI_VsI = CurModel.Inversion.Velocity(1)/CurModel.Inversion.Velocity(2);
%                         Report(jc).M11 = CurModel.Inversion.M11;
%                         Report(jc).M12 = CurModel.Inversion.M12;
%                         Report(jc).M22 = CurModel.Inversion.M22;
%                         Report(jc).Miso = CurModel.Inversion.Miso;
%                         Report(jc).Mdc = CurModel.Inversion.Mdc;
%                         Report(jc).eigMax = CurModel.Inversion.eigMax;
%                         Report(jc).eigMin = CurModel.Inversion.eigMin;
%                         Report(jc).Angle = CurModel.Inversion.Angle;
%                         Report(jc).eigVector = CurModel.Inversion.eigVector;
%                     end
                    filename = [err '_' num2str(CurrentFileNumber) '_' FilePath{CurrentFileNumber,1}(1:end-4) '.png'];
                    C = getframe(Fig);
                    imwrite(C.cdata,fullfile('data',filename));
                    end;
%                     print(Fig, '-dpng','-r300', fullfile('E:pics_gui',filename))
%         save('Report','Report');
%                     CurrentFileNumber = CurrentFileNumber + 1;
%         
%                 end
%                 
        
%         Key=evt.Key;
%         switch Key
%             case {'rightarrow'}
%                 if CurrentFileNumber + 1 <= NumberFiles
%                     CurrentFileNumber = CurrentFileNumber + 1;
%                 end
%             case {'leftarrow'}
%                 if CurrentFileNumber - 1 >= 1
%                     CurrentFileNumber = CurrentFileNumber - 1;
%                 end
%             otherwise
%                 return;
%         end
%         
%         tmp = CurrentFileNumber;
%         save('CurrentFileNumber','tmp')
%         loaddata;
        
    end

    function cellselectioncallback(~,evt)
        CurrentFileNumber = evt.Indices(1);
        
        tmp = CurrentFileNumber;
        save('CurrentFileNumber','tmp')
        loaddata();
    end

    function DetrendApply(~,~)
        if ~isnan(CurModel.TimeVp(2))
            getDetrendedAmplitude('P')
            PlotHodogram('P')
            PlotRadiation('P')
        end
        
        if ~isnan(CurModel.TimeVs(2))
            getDetrendedAmplitude('S')
            
            PlotHodogram('S')
            PlotRadiation('S')
        end
        CurModel.Detrend = get(findobj('tag','Detrend'),'value');
        Model = CurModel;
        save(fullfile(GeneralPath,FilePath{CurrentFileNumber,1}),'Model')
    end

    function Inversion(~,~)
        delete(findobj('tag','inv'))
        if isnan(CurModel.TimeVp(2)) || isnan(CurModel.TimeVs(2))
            return;
        end
        if isnan(CurModel.AmplitudeVp(2)) || isnan(CurModel.AmplitudeVs(2))
            return;
        end
        dtp = round(abs(CurModel.TimeVp([1 3]) - CurModel.TimeVp(2))/CurModel.dt);
        ints = min([dtp DefaultSmoothing]);
        SmoothingP = dtp(1) + (-ints:ints) + 1;
        
        dts = round(abs(CurModel.TimeVs([1 3]) - CurModel.TimeVs(2))/CurModel.dt);
        ints = min([dts DefaultSmoothing]);
        SmoothingS = dts(1) + (-ints:ints) + 1;
        
        % max(abs(RR(cs+(-ints:ints),:)),[],1)'
        % tmprt_p = [RR(cp,:)' TT(cp,:)'];
        % tmprt_s = [RR(cs,:)' TT(cs,:)'];
        tmpRp = zeros(size(CurModel.UX,2),1);
        tmpTp = zeros(size(CurModel.UX,2),1);
        
        tmpRs = zeros(size(CurModel.UX,2),1);
        tmpTs = zeros(size(CurModel.UX,2),1);
        
        URp = CurModel.HodogramVp(:,1:size(CurModel.UX,2));
        UTp = CurModel.HodogramVp(:,size(CurModel.UX,2)+(1:size(CurModel.UX,2)));
        
        URs = CurModel.HodogramVs(:,1:size(CurModel.UX,2));
        UTs = CurModel.HodogramVs(:,size(CurModel.UX,2)+(1:size(CurModel.UX,2)));
        for k = 1:size(URs,2)
            tmpd = URp(SmoothingP,k);
            ind = find(abs(tmpd) == max(abs(tmpd(:))),1,'first');
            tmpRp(k,1) = tmpd(ind);
            
            tmpd = UTp(SmoothingP,k);
            ind = find(abs(tmpd) == min(abs(tmpd(:))),1,'first');
            %             tmpTp(k,1) = tmpd(ind);
            tmpTp(k,1) = 0;
            
            tmpd = UTs(SmoothingS,k);
            ind = find(abs(tmpd) == max(abs(tmpd(:))),1,'first');
            tmpTs(k,1) = tmpd(ind);
            
            tmpd = URs(SmoothingS,k);
            ind = find(abs(tmpd) == min(abs(tmpd(:))),1,'first');
            %             tmpRs(k,1) = tmpd(ind);
            tmpRs(k,1) = 0;
            
        end
        tmprt_p = [tmpRp tmpTp];
        tmprt_s = [tmpRs tmpTs];
        
        %         tmprt_p = [tmpxy_p(:,1).*v1(:,1) + tmpxy_p(:,2).*v1(:,2) ...
        %             tmpxy_p(:,1).*v2(:,1) + tmpxy_p(:,2).*v2(:,2)];
        
        UXYp = [tmprt_p(:,1).*CurModel.v1(:,1) + tmprt_p(:,2).*CurModel.v2(:,1)...
            tmprt_p(:,1).*CurModel.v1(:,2) + tmprt_p(:,2).*CurModel.v2(:,2)];
        UXYs = [tmprt_s(:,1).*CurModel.v1(:,1) + tmprt_s(:,2).*CurModel.v2(:,1)...
            tmprt_s(:,1).*CurModel.v1(:,2) + tmprt_s(:,2).*CurModel.v2(:,2)];
        
        
        Receiver = CurModel.Receiver(RadInterval,1:2); %[x,y]
        Data = [UXYp(RadInterval,:);UXYs(RadInterval,:)];
        %         Data = UXYp(interval,:);
        %         Data = UXYs(interval,:);
        Source = CurModel.Media.Source; %[x,y]
        Velocity = [CurModel.Media.Vp0 CurModel.Media.Vs0];
        %         Velocity = [R/(Tp-T0),R/(Ts-T0)]/1000;
        %         M0 = [0 1;1 0;]*(-1/sqrt(2));
        tmp = rand(3,1);
        M0 = [tmp(1) tmp(2);tmp(2) tmp(1)];
        K = max(abs(Data(:)));
        IModel = struct('Source',Source,...
            'Receiver',Receiver,...
            'rho',CurModel.Media.Rho,'Velocity',Velocity,'M0',M0,'K',K);
        
        Noize = randn(size(Data));
        Noize = max(abs(Data(:)))*Noize./max(abs(Noize(:)));
        Data = Data + .0*Noize;
        %         %%%% normalize input data
        %                 [x,y] = F_ISO_AMG(IModel);
        %                 Data0 = [x;y];
        %                 Data = max(abs(Data0(:)))*Data/max(abs(Data(:)));
        
        %%%% least squares
        %                 [~,~,~,~,Rp,Rs] = F_ISO_AMG(IModel);
        %                 D_linear = reshape(Data',[],1); % observed data
        %                 A = [Rp;Rs]; % observation design response
        %
        %                 M_new = pinv(A'*A)*(A')*D_linear;
        %                 VelocityI = Velocity;
        
        
        %%%%%%% lsqnonlin
        %%% both waves
        %         x0 = [0 1 0 Velocity];
        %         lb = [-1 - 1 -1 .1 .05];
        %         ub = [1 1 1 2 2];
        %                 xp = lsqnonlin(@MPS_Inversion,x0,[],[],[],IModel,Data);
        %                 MI_lsqnonlin = xp(1:3);
        %                 M_new = MI_lsqnonlin;
        %                 VelocityI = [xp(4) xp(5)];
        
        %         %%%% only S wave
        %         xp = lsqnonlin(@MPS_Inversion,rand(4,1),[],[],[],IModel,Data);
        %         MI_lsqnonlin = xp(1:3);
        %         M_new = MI_lsqnonlin;
        %         VelocityI = [Velocity(1) xp(4)];;
        
        %         %%%% only mt
        %         xp = lsqnonlin(@MPS_Inversion,rand(3,1),[],[],[],IModel,Data);
        %         MI_lsqnonlin = xp(1:3);
        %         M_new = MI_lsqnonlin;
        %         VelocityI = Velocity;
        
        %         %%%%%%% P and S separetaly P
        %         x0 = [0 1 0 Velocity];
        %         warning off;
        %         lb = [-inf -inf -inf .5*Velocity(1)];
        %         ub = [inf inf inf 2*Velocity(1)];
        %         xp = lsqcurvefit(@MPS_Inversion_curvP,x0,IModel,Data(:),lb,ub);
        %         M_new = xp(1:3);VelocityI = [xp(4) Velocity(2)];
        
        %         %%%%%% P and S separetaly S
        %         x0 = [0 1 0 Velocity(2)];
        %         warning off;
        %         lb = [-inf -inf -inf .5*Velocity(2)];
        %         ub = [inf inf inf 2*Velocity(2)];
        %         xp = lsqcurvefit(@MPS_Inversion_curvP,x0,IModel,Data(:),lb,ub);
        %         M_new = xp(1:3);VelocityI = [Velocity(1) xp(4) ];
        
        %%%%%%% lsqcurvefit
        
        %%%% P and S waves
        x0 = [0 1 0 Velocity];
        %         warning off;
        lb = [-1 -1 -1 .1*Velocity];
        ub = [1 1 1 2*Velocity];
        xp = lsqcurvefit(@MPS_Inversion_curv,x0,IModel,Data(:),lb,ub);
        M_new = xp(1:3);VelocityI = xp(4:5);
        
        %%%% S wave
        %         x0 = rand(1,4);
        %         lb = [-inf -inf -inf eps];
        %         ub = [inf inf inf Velocity(1)];
        %         warning off;
        %         xp = lsqcurvefit(@MPS_Inversion_curv,x0,IModel,Data,lb,ub);
        %         M_new = xp(1:3);VelocityI = [Velocity(1) xp(4)];
        
        % %%%% only mt
        %         x0 = rand(1,3);
        %         lb = [-inf -inf -inf];
        %         ub = [inf inf inf];
        %         warning off;
        %         xp = lsqcurvefit(@MPS_Inversion_curv,x0,IModel,Data,lb,ub);
        %         M_new = xp(1:3);VelocityI = Velocity;
        
        IModel.Velocity = VelocityI;
        IModel.M0 = [M_new(1) M_new(2);M_new(2) M_new(3)];
        IModel.Receiver = CurModel.Receiver(:,1:2);
        %%%% decomposition
        [eigVector,eigV]=eig(IModel.M0);
        [eigV,j2] = sort(diag(eigV),'descend');
        eigVector = eigVector(:,j2);
        Angle = atan2(eigVector(2,1),eigVector(1,1))*180/pi;
        
        %----------------------------------------------------------------------------------------
        % isotropic part of the moment tensor
        %----------------------------------------------------------------------------------------
        Miso = 100*sum(eigV)/2/max(abs(eigV(:)));
        Mdc = 100 - Miso;
        
        
        IModel.M11 = IModel.M0(1,1);
        IModel.M12 = IModel.M0(1,2);
        IModel.M22 = IModel.M0(2,2);
        
        IModel.eigMax = max(eigV);
        IModel.eigMin = min(eigV);
        
        IModel.Mdc = Mdc;
        IModel.Miso = Miso;
        IModel.Angle = Angle;
        IModel.eigVector = eigVector(:,1);
        
        plotInversion(IModel)
        Model = CurModel;
        CurModel.Inversion = IModel;
        Model.Inversion = IModel;
        save(fullfile(GeneralPath,FilePath{CurrentFileNumber,1}),'Model')
        
        %         if exist(fullfile(GeneralPath,'At',[CurModel.Name '_TimeAmp.mat']),'file')
        %             tmp = load(fullfile(GeneralPath,'At',[CurModel.Name '_TimeAmp.mat']));
        %             ModelTA = tmp.ModelTA;
        %         end
        %         ModelTA.(['Inversion_' num2str(currad)]) = IModel;
        %         save(fullfile(GeneralPath,'At',[CurModel.Name '_TimeAmp']),'ModelTA')
        
    end

    function plotInversion(Inversion)
        [up,us] = F_ISO_AMG(Inversion);
        
        D = [up;us];
        D = Inversion.K*D./max(abs(D(:)));
        Ap = sqrt(sum(D(1:length(CurModel.v1),:).^2,2));
        As = sqrt(sum(D(length(CurModel.v1)+(1:length(CurModel.v1)),:).^2,2));
        RFp = [Ap.*CurModel.v1(:,1) Ap.*CurModel.v1(:,2)]; % radiation func p
        RFs = [As.*CurModel.v1(:,1) As.*CurModel.v1(:,2)]; % radiation func s
        
        
        c1 = plot(Ax3,RFp(:,1),RFp(:,2),'.b','tag','inv');hold on;
        c2 = plot(Ax3,RFs(:,1),RFs(:,2),'.r','tag','inv');hold on;
        legend(Ax3,[c1,c2],sprintf('Vp = %.f',Inversion.Velocity(1)),sprintf('Vs = %.f',Inversion.Velocity(2)))
        
        ylim = get(Ax3,'ylim');
        if isfield(Inversion,'eigVector')
            plot(Ax3,Inversion.eigVector(1)*[-.5 .5]*ylim(1),Inversion.eigVector(2)*[-.5 .5]*ylim(1),'k');
        end
        delete(findobj('tag','motext'));
        text(0, .9*ylim(1),sprintf('[%.3f, %.3f, \n %.3f, %.3f]',Inversion.M0(1,1),Inversion.M0(1,2),Inversion.M0(2,1),Inversion.M0(2,2)),'Parent',Ax3,'tag','motext')
    end
end