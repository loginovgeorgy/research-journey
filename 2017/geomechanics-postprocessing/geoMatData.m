%%% read geomodeling mat data;
function aaa
close all
path  = 'data';
datalist = dir(fullfile(path,'*.mat'));
Nf = length(datalist);
maxrad = 5;
curfile = 1;
% if exist('curfile.mat','file')
% curfile = load(('curfile.mat'));
% curfile = curfile.tmp;
% else
% curfile = 1;
% end
currad = 1;
screensize = get(0,'screensize');
P0 = screensize(3:4)*.8;
figure('Units','Pixels','Position',[(screensize(3:4)-P0)/2 P0]);
AxP = [(P0(1)-40)/6 P0(2)-150];
Ax1 = axes('Units','Pixels','Position',[40+0*AxP(1) 100 AxP]);
Ax2 = axes('Units','Pixels','Position',[50+1*AxP(1) 100 AxP],'ytick',[]);
Ax3 = axes('Units','Pixels','Position',[60+2*AxP(1) 100 AxP],'ytick',[]);
Ax4 = axes('Units','Pixels','Position',[70+3*AxP(1) 100 AxP],'ytick',[]);
Ax5 = axes('Units','Pixels','Position',[100+4*AxP(1) 100 AxP(2)/2-50 AxP(2)/2-50]);
Ax6 = axes('Units','Pixels','Position',[100+4*AxP(1) 100+AxP(2)/2+25 AxP(2)/2-50 AxP(2)/2-50]);
rho = 2.4; % плотность (г/см^3);
K_a = 0.03050; % модуль сжатия (Мбар=10^11 Па)
M_U = 0.02480; % модуль сдвига (Мбар=10^11 Па)

rho = rho*.001/(.01^3); %transfer to kg/m^3
K_a = K_a*1e11; %transfer to H/m^2
M_U = M_U*1e11; %transfer to H/m^2
VP0 = sqrt((K_a+4*M_U/3)/rho); % m/s
VS0 = sqrt((M_U)/rho); % m/s
jj = 1501;
kk = 1501;

j_fr = jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;


global UXYp UXYs T0 Model RR TT XX YY v1 v2 dt normK Tp Ts R Rec

set(gcf,'WindowButtonUpFcn','set(gcf,''WindowButtonMotionFcn'',[])');
set(gcf,'KeyPressFcn',@C_KeyPressFcn)
H = uicontrol('style','text','tag','VpVs','units','pixels','position',[1 5 P0(1)/3 30],'fontsize',15,'fontweight','bold');

H1 = uicontrol('style','text','tag','modeltitle','units','pixels','position',[1 35 P0(1) 30],'fontsize',15,'fontweight','bold');
H2 = uicontrol('style','pushbutton','string','inversion',...
    'tag','inversion','units','pixels','position',[1 65 100 20],'fontsize',15,'fontweight','bold',...
    'CAllback',@Inversion);

set([Ax1;Ax2;Ax3;Ax4;Ax5;Ax6;H;H1;H2],'Units','Normalized')
clearvariables
plotdata

    function clearvariables()
        UXYp = [];
        UXYs = [];
        T0 = 0;
        Model = [];
        RR = [];
        TT = [];
        XX = 0;
        YY = 0;
        v1 = [];
        v2 = [];
        dt = 0;
        normK = 1;
        Tp = 0;
        Ts = 0;
        R = 1;
        Rec = [];
    end

    function plotdata
        
        
        tmp = load(fullfile(path,datalist(curfile).name));
        %         if ~isfield(tmp.Model,['UX_' num2str(currad)])
        %         while (any(isfield(tmp.Model,{'UX_1';'UX_2';'UX_3';'UX_4';'UX_5';})))
        %             tmp = load(fullfile(path,datalist(curfile).name));
        %             curfile = curfile+1;
        %         end
        %         end
        Model = tmp.Model;
        
        %         while (any(isfield(Model,['UX_' num2str(currad)])))
        %             currad = currad+1;
        %         end
        XX = Model.(['UX_' num2str(currad)]);
        YY = Model.(['UY_' num2str(currad)]);
        Rec = Model.(['Rec_' num2str(currad)]);
        save((['Rec_' num2str(currad)]),'Rec')
        %         XX = detrend(XX);
        %         YY = detrend(YY);
        
        
        XYp1(:,1) = Rec(:,1) - mean(Rec(:,1));
        XYp1(:,2) = Rec(:,2) - mean(Rec(:,2));
        
        %         Rad = max(sqrt(sum(XYp1.^2,2)));
        v1 = XYp1./repmat(sqrt(sum(XYp1.^2,2)),1,2);
        v2 = ([0 1;-1 0]*v1')';
        
        R = max(sqrt(sum(XYp1.^2,2)))-1;
        
        Ns = size(XX,1);
        %         Nr = size(XX,2);
        
        %         RR = XX.*repmat(v1(:,1)',Ns,1) + YY.*repmat(v1(:,2)',Ns,1);
        %         TT = XX.*repmat(v2(:,1)',Ns,1) + YY.*repmat(v2(:,2)',Ns,1);
        
        RR = XX.*repmat(v1(:,1)',Ns,1) + YY.*repmat(v1(:,2)',Ns,1);
        TT = XX.*repmat(v2(:,1)',Ns,1) + YY.*repmat(v2(:,2)',Ns,1);
        %%
        A = 20;
        K = 1;
        Ns2 = 3000;
        jrec = 1:9:180;
        %         v1 = v1(jrec,:);
        if Ns<Ns2
            Ns2 = Ns;
        end
        jtime = 1:Ns2;
        %         XX = XX(:,jrec);
        %         YY = YY(:,jrec);
        RR2 = RR(jtime,jrec);
        TT2 = TT(jtime,jrec);
        XX2 = XX(jtime,jrec);
        YY2 = YY(jtime,jrec);
        
        Ns = size(RR2,1);
        Nr = size(RR2,2);
        
        Time = Model.(['Time_' num2str(currad)]);
        Time = Time(jtime);
        T0 = Time(1);
        dt = Time(2) - Time(1);
        % close all
        PlotFunc = @(x,s,r,jrec) x + repmat(sort(repmat(jrec,1,1)),s,1);
        
        normK = max([max(abs(RR2(:))) max(abs(TT2(:)))]);
        TT2 = TT2./normK;
        RR2 = RR2./normK;
        XX2 = XX2./normK;
        YY2 = YY2./normK;
        
        delete(get(Ax1,'Children'))
        delete(get(Ax2,'Children'))
        delete(get(Ax3,'Children'))
        delete(get(Ax4,'Children'))
        delete(get(Ax5,'Children'))
        delete(get(Ax6,'Children'))
        plot(Ax1,Time,K*PlotFunc(A*RR2,Ns,Nr,jrec),'k');hold on;
        plot(Ax2,Time,K*PlotFunc(A*TT2,Ns,Nr,jrec),'k');hold on;
        plot(Ax3,Time,K*PlotFunc(A*XX2,Ns,Nr,jrec),'k');hold on;
        plot(Ax4,Time,K*PlotFunc(A*YY2,Ns,Nr,jrec),'k');hold on;
        %         plot(Ax3,[j_fr,j_fr],[k_fr0 k_frkk],'r')
        
        % title(Ax1,sprintf('R = %.f; Vp = %f; Vs = %f',R,VP0,VS0),'interpreter','none')
        %         title(Ax2,sprintf('%s RT File: %.f; Rad: %.f',Model.Name,curfile,currad),'interpreter','none')
        set(findobj('tag','modeltitle'),'string',sprintf('Model:  %s; Radius = %.f; Calculated Vp = %.1f; Vs = %.1f',Model.Name,R,VP0,VS0))
        set(Ax1,'ytick',jrec,'ylim',[min(jrec)-1 max(jrec)+1],'xlim',[Time(1) Time(end)])
        set([Ax2;Ax3;Ax4],'ytick',[],'ylim',[min(jrec)-1 max(jrec)+1],'xlim',[Time(1) Time(end)],'nextplot','add')
        set(Ax1,'ButtonDownFcn',@CButtonDownFcn,'tag','P','nextplot','add')
        set(Ax2,'ButtonDownFcn',@CButtonDownFcn,'tag','S','nextplot','add')
        
        quiver(Ax6,Rec(jrec,1),Rec(jrec,2),v1(jrec,1),v1(jrec,2),'b');hold on;
        quiver(Ax6,Rec(jrec,1),Rec(jrec,2),v2(jrec,1),v2(jrec,2),'r')
        plot(Ax6,[j_fr,j_fr],[k_fr0 k_frkk],'k')
        title(Ax1,'UR');
        title(Ax2,'UT');
        title(Ax3,'UX');
        title(Ax4,'UY');
        title(Ax5,'Diagram. Blue - P-Wave; Red - S');
        title(Ax6,'UR UT components scheme');
        axis(Ax6,'tight','equal')
        for k = 1:length(jrec)
            text(Rec(jrec(k),1),Rec(jrec(k),2),num2str(jrec(k)),'horizontalalignment','center');
        end
        axis(Ax5,'equal','square');
        if exist(fullfile(path,'At',[Model.Name '_TimeAmp.mat']),'file')
            tmp = load(fullfile(path,'At',[Model.Name '_TimeAmp.mat']));
            ModelTA = tmp.ModelTA;
            if isfield(ModelTA,['TP_' num2str(currad)])
                PlotPeakTime('P',ModelTA.(['TP_' num2str(currad)]),[min(jrec)-1 max(jrec)+1])
                PlotRadiation('tp',ModelTA.(['TP_' num2str(currad)]));
            end
            
            if isfield(ModelTA,['TS_' num2str(currad)])
                PlotPeakTime('S',ModelTA.(['TS_' num2str(currad)]),[min(jrec)-1 max(jrec)+1])
                PlotRadiation('ts',ModelTA.(['TS_' num2str(currad)]));
            end
            
            if isfield(ModelTA,['Inversion_' num2str(currad)])
                plotInversion(ModelTA.(['Inversion_' num2str(currad)]));
            end
        end
        %         axis tight;
    end

    function linebdfnc(~,~,tag)
        set(gcf,'WindowButtonMotionFcn',{@MovePeak,tag});
    end

    function CButtonDownFcn(src,~)
        tag = get(src,'tag');
        
        cp = round((get(src,'currentpoint')-T0)/dt)+1;
        
        ylim = get(src,'ylim');
        PlotPeakTime(tag,cp,ylim)
        PlotRadiation(tag,cp(1,1))
        
    end
    function PlotPeakTime(tag,cp,ylim)
        switch tag
            case {'P'}
                delete(findobj('tag','tp'));
                Tp = cp(1,1)*dt + T0;
                plot(Ax1,cp(1,1)*[1 1]*dt + T0,ylim,'b','linewidth',2,...
                    'tag','tp','ButtonDownFcn',{@linebdfnc,'tp'});
                plot(Ax2,cp(1,1)*[1 1]*dt + T0,ylim,'b','tag','tp','linewidth',2);
                plot(Ax3,cp(1,1)*[1 1]*dt + T0,ylim,'b','tag','tp','linewidth',2);
                plot(Ax4,cp(1,1)*[1 1]*dt + T0,ylim,'b','tag','tp','linewidth',2);
            case 'S'
                Ts = cp(1,1)*dt + T0;
                
                delete(findobj('tag','ts'));
                plot(Ax2,cp(1,1)*[1 1]*dt + T0,ylim,'r','linewidth',2,...
                    'tag','ts','ButtonDownFcn',{@linebdfnc,'ts'});
                plot(Ax1,cp(1,1)*[1 1]*dt + T0,ylim,'r','tag','ts','linewidth',2);
                plot(Ax3,cp(1,1)*[1 1]*dt + T0,ylim,'r','tag','ts','linewidth',2);
                plot(Ax4,cp(1,1)*[1 1]*dt + T0,ylim,'r','tag','ts','linewidth',2);
        end
        setvpvs
    end

    function PlotRadiation(tag,cp)
        
        if exist(fullfile(path,'At',[Model.Name '_TimeAmp.mat']),'file')
            tmp = load(fullfile(path,'At',[Model.Name '_TimeAmp.mat']));
            ModelTA = tmp.ModelTA;
        end
        ints = 10;
        switch tag
            case {'P';'tp'}
                
                delete(findobj('tag','rp'));
                Ap = max(abs(RR(cp+(-ints:ints),:)),[],1)';
                Rp = [Ap.*v1(:,1) Ap.*v1(:,2)];
                plot(Ax5,Rp(:,1),Rp(:,2),'b','tag','rp');
                %                 axis(Ax3,'tight','equal');

                ModelTA.(['TP_' num2str(currad)]) = cp(1,1);
                ModelTA.(['AP_' num2str(currad)]) = Ap;
                ModelTA.(['RP_' num2str(currad)]) = Rp;
                ModelTA.(['UXYp_' num2str(currad)]) = [XX(cp,:)' YY(cp,:)'];

            case {'S';'ts'}
                
                delete(findobj('tag','rs'));
                Ap = max(abs(TT(cp+(-ints:ints),:)),[],1)';
                
                Rp = [Ap.*v1(:,1) Ap.*v1(:,2)];
                plot(Ax5,Rp(:,1),Rp(:,2),'r','tag','rs');
                %                 axis(Ax3,'tight','equal');

                ModelTA.(['TS_' num2str(currad)]) = cp(1,1);
                ModelTA.(['AS_' num2str(currad)]) = Ap;
                ModelTA.(['RS_' num2str(currad)]) = Rp;
                ModelTA.(['UXYs_' num2str(currad)]) = [XX(cp,:)' YY(cp,:)'];
        end
        if ~exist(fullfile(path,'At'),'dir')
            mkdir(fullfile(path,'At'))
        end
        set(Ax5,'nextplot','add','ylim',[-normK normK]*.9,'xlim',[-normK normK]*.9)
        save(fullfile(path,'At',[Model.Name '_TimeAmp']),'ModelTA')
        
    end
    function MovePeak(~,~,tag)
        
        src = findobj('tag',tag);
        cp = get(gca,'currentpoint');
        xlim = get(gca,'xlim');
        if cp(1,1)<xlim(1) || cp(1,1)>xlim(2);
            return;
        end
        cp = round((cp-T0)/dt)+1;
        PlotRadiation(tag,cp(1,1))
        set(src,'XData',cp(1,1)*[1 1]*dt + T0);
        switch tag
            case {'P';'tp'}
                Tp = cp(1,1)*dt + T0;
            case {'S';'ts'}
                Ts = cp(1,1)*dt + T0;
        end
        setvpvs
    end

    function setvpvs()
        if isempty(any([R Tp T0 Ts]))
            return;
        end
        set(findobj('tag','VpVs'),'string',sprintf('Measured Vp = %.1f; Vs %.1f',R/(Tp-T0),R/(Ts-T0)))
        % set(findobj('tag','VpVs'),'string',sprintf('Vp %f; Vs %f',Tp,Ts))
    end

    function C_KeyPressFcn(~,evt)
        
        Key=evt.Key;
        
        switch Key
            case {'rightarrow'}
                if currad + 1 <= maxrad
                    currad = currad + 1;
                else
                    if curfile + 1 <= Nf
                        curfile = curfile + 1;
                        currad = 1;
                    end
                end
            case {'leftarrow'}
                if currad - 1 >= 1
                    currad = currad - 1;
                else
                    if curfile - 1 >= 1
                        curfile = curfile - 1;
                        currad = maxrad;
                    end
                end
                
                
        end
        tmp = curfile;
        save('curfile','tmp')
        
        clearvariables
        plotdata
    end
    function Inversion(~,~)
        delete(findobj('tag','inv'))
        if isempty(Tp) || isempty(Ts)
            return;
        end
        ints = 1;
        
        cp = round((Tp - T0)/dt);
        cs = round((Ts - T0)/dt);
%         RRp = max(abs(TT(cp+(-ints:ints),:)),[],1)';
%         TTp = max(abs(RR(cp+(-ints:ints),:)),[],1)';
%         UXYp = [RRp.*v1(:,1) + TTp.*v2(:,1) ...
%             RRp.*v1(:,2) + TTp.*v2(:,2)];
%         
%         RRs = max(abs(TT(cs+(-ints:ints),:)),[],1)';
%         TTs = max(abs(RR(cs+(-ints:ints),:)),[],1)';
%         UXYs = [RRs.*v1(:,1) + TTs.*v2(:,1) ...
%             RRs.*v1(:,2) + TTs.*v2(:,2)];
        
        UXYp = [XX(cp,:)' YY(cp,:)'];
        UXYs = [XX(cs,:)' YY(cs,:)'];
        
        interval = [1:80 100:180];
        Receiver = Rec(interval,1:2); %[x,y]
        Data = [UXYp(interval,:);UXYs(interval,:)];
%         Data = UXYp(interval,:);
%         Data = UXYs(interval,:);
        Source = [j_fr k_fr0]; %[x,y]
        Velocity = [VP0 VS0];
        %         Velocity = [R/(Tp-T0),R/(Ts-T0)]/1000;
        M0 = [0 1;1 0;]*(-1/sqrt(2));
%                 tmp = rand(3,1);
%                 M0 = [tmp(1) tmp(2);tmp(2) tmp(1)];
        K = max(abs(Data(:)));
        IModel = struct('Source',Source,...
            'Receiver',Receiver,...
            'rho',rho,'Velocity',Velocity,'M0',M0,'K',K);
        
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
        warning off;
        lb = [-inf -inf -inf .1*Velocity];
        ub = [inf inf inf 2*Velocity];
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
        IModel.Receiver = Rec(:,1:2);
        
        plotInversion(IModel)
        if exist(fullfile(path,'At',[Model.Name '_TimeAmp.mat']),'file')
            tmp = load(fullfile(path,'At',[Model.Name '_TimeAmp.mat']));
            ModelTA = tmp.ModelTA;
        end
        ModelTA.(['Inversion_' num2str(currad)]) = IModel;
        save(fullfile(path,'At',[Model.Name '_TimeAmp']),'ModelTA')
    end

    function plotInversion(IModel)
        [up,us] = F_ISO_AMG(IModel);
        
        D = [up;us];
        D = IModel.K*D./max(abs(D(:)));
        Ap = sqrt(sum(D(1:length(v1),:).^2,2));
        As = sqrt(sum(D(length(v1)+(1:length(v1)),:).^2,2));
        RFp = [Ap.*v1(:,1) Ap.*v1(:,2)]; % radiation func p
        RFs = [As.*v1(:,1) As.*v1(:,2)]; % radiation func s
        
        
        c1 = plot(Ax5,RFp(:,1),RFp(:,2),'.-b','tag','inv');hold on;
        c2 = plot(Ax5,RFs(:,1),RFs(:,2),'.-r','tag','inv');hold on;
        legend(Ax5,[c1,c2],sprintf('%.3f',IModel.Velocity(1)),sprintf('%.3f',IModel.Velocity(2)))
    end
end