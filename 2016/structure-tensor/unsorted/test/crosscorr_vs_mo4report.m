clear variables;close all;
files = {'SEG_synth';'SynthEAGE';'6525';'2514';'2517';'7200';'2436';'2836';'821';};
% files = {'2436'};
printing = 0;
path = 'Figures';
dt = .002;
flatten = 100;
Func2Plot = @(x) repmat(1:size(x,2),size(x,1),1) + x./repmat(max(abs(x)),size(x,1),1)/2;
% Func2Plot = @(x) repmat(1:size(x,2),size(x,1),1) + x./max(abs(x(:)))/2;
np = 40;
patchnum = 1:np;
for k = 1
    close all;
    filename = files{k};
    
    load(['Stacks_' filename '.mat']);
    Stack_ST = detrend(Stack_ST,'constant');
    tshift_mov = triggerST.iTau0;
    tshift_mov = round(tshift_mov/dt);
    
    %%%%%%%%%%%%% XCORR %%%%%%%%%%%%%
%     Stack_ST = F_filtering(Stack_ST,dt);
    [Ns, Np] = size(Stack_ST);
    [time_shift_ST, prominence_ST, tracesMov_ST, fullStack_ST, xcorr_full,OUTlier,Inlier,xcorr_full2] = F_CrossCorrelations(Stack_ST,tshift_mov,flatten);
    [~,i_st] = max(prominence_ST);
    tmp = [(1:np)' prominence_ST];
    tmp(isnan(prominence_ST),:)=[];
    tmp = flipud(sortrows(tmp,2));
    Patches = tmp(:,1);
    
%     time_shift_ST = time_shift_ST(Patches,:)';
    t_curves = time_shift_ST(Patches(1:4),:)';
%     OUTlier = logical(OUTlier(Patches,:));
%     Inlier = logical(Inlier(Patches,:));
    correct = patchnum(Inlier(Patches(1),:));
    outlier = patchnum(OUTlier(Patches(1),:));
    prominence_ST = prominence_ST(Patches);
    
    
    t_curves = t_curves - repmat(t_curves(i_st,:),size(t_curves,1),1);
    best = t_curves(:,1) - t_curves(i_st,1); 
    tshift_mov = round(tshift_mov - tshift_mov(i_st));
    delta = F_FindDelta(tshift_mov,t_curves(:,1));
    t_curves = round(t_curves + delta);
    
    [prominence_st,moveout_st,fstack_st] = F_getProminence(Stack_ST,t_curves(:,1),flatten,logical(OUTlier(1,:)));
    [prominence_mov,moveout_mov,fstack_mov] = F_getProminence(Stack_MO,tshift_mov,flatten);
    
    [~,L] = max(fstack_st);
    figure;
    Rec = triggerST.receiverCoordinates;
    xx = linspace(min(Rec(:,1)),max(Rec(:,1)),50);
    yy = linspace(min(Rec(:,1)),max(Rec(:,1)),50);
%     for jp = 1:Np
%         xRecIn = triggerST.receiverCoordinates((jp-1)*48+1:(jp)*48,:);
%         Dx = triggerST.dX(L+best(jp)-20,jp);
%         Dy = triggerST.dY(L+best(jp)-20,jp);
%         Dt = triggerST.dT(L+best(jp)-20,jp)/12500;
%         X1X3 = [xRecIn(1,:); xRecIn(12,:); xRecIn(48,:); xRecIn(37,:)];
%         x0 = mean(xRecIn(:,1));
%         y0 = mean(xRecIn(:,2));
%         tfil =- Dx*(X1X3(:,1)-x0)/Dt - Dy*(X1X3(:,2)-y0)/Dt;
%         
%         Dx = Dx/norm([Dx Dy Dt]);Dy = Dx/norm([Dx Dy Dt]);Dt = Dx/norm([Dx Dy Dt]);
%         quiver3(x0,y0,L+best(jp),Dx,...
%             Dy,Dt,'MaxHeadSize',30,...
%             'AutoScaleFactor',1000,'Color',[1 .1 .1],...
%             'linewidth',2);hold on;
% %         quiver(x0,y0,-Dx*1000000,...
% %             -Dy*1000000,'MaxHeadSize',300,...
% %             'AutoScaleFactor',10,'Color',[1 .1 .1],...
% %             'linewidth',2);hold on;
%     end
       
    
    
    %%%%%%%%%%%%% PLOTTING %%%%%%%%%%%%%
        %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Traces: ST _ MO 
%     FF = figure('name','Traces','color',[1 1 1],'units','CENTIMETERS','position',[5 5 29.7 21.00]);
%     
%     AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 13 19],'nextplot','add','box','on');
%     AXES(2) = axes('parent',FF,'Units','CENTIMETERS','position',[16.25 1.25 13 19],'nextplot','add','box','on');
%     
%     t_st_P = Func2Plot(Stack_ST);
%     t_mo_P = Func2Plot(Stack_MO);
%     
%     plot(AXES(1),t_st_P,'color',[0 0 .8]);hold on;
%     plot(AXES(2),t_mo_P,'color',[0 .8 0]);hold on;
%     
%     title(AXES(1),['Structure-Tensor Patched Data ' filename])
%     title(AXES(2),['Hyperbolic Patched Data ' filename])
% 
%     set(AXES,'ytick',1:40,'fontsize',12);
%     axis(AXES,'tight');
%     ylabel(AXES(1),'Patch');xlabel(AXES(1),'Sample')
%     ylabel(AXES(2),'Patch');xlabel(AXES(2),'Sample')
%     if printing == 1
%         style = hgexport('factorystyle');
%         style.Bounds = 'tight';
%         hgexport(gcf,'-clipboard',style,'applystyle',true);
%         print('-dpng',fullfile(path,[filename '_Traces_ST_MO' '.png']))
%     end
    
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% XCorrFull
    clear AXES
    FF = figure('name','XCorr','color',[1 1 1],'units','CENTIMETERS','position',[0 0 13 19]);
    AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[2 2 10.5 16],'nextplot','add','box','on','fontsize',16);
    xcorrplot = Func2Plot(squeeze(xcorr_full(:,:,i_st)));
    xtime =(0:size(Stack_ST,1)-1)*dt;xtime = [-fliplr(xtime) xtime(2:end)];
    plot(AXES(1),xtime,xcorrplot,'color',[0 0 .8]);hold on;
    plot(AXES(1),xtime,xcorrplot(:,i_st),'color',[1 0 0]);hold on;
    plot(AXES(1),xtime,Func2Plot(squeeze(xcorr_full2(:,:,i_st))),'k','linewidth',2);hold on;
    plot([0 0],[0 41],'.-.k');
    axis(AXES,'tight')
    set(gca,'ytick',1:2:40,'fontsize',16,'ylim',[0 41]);
    
%     ylabel(AXES(1),'Номер трассы');xlabel(AXES(1),'Время, с')
ylabel(AXES(1),'Patch');xlabel(AXES(1),'Time, s')
%     title(AXES(1),['Cross-correlations' filename ' patch ' num2str(i_st)])
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dpng','-r100',fullfile(path,[filename '_FullXCorr' '.png']))
    end
     aa = plot(AXES(1),nan,nan,'color',[0 0 0]);hold on;
     bb = plot(AXES(1),nan,nan,'color',[0 0 .8]);hold on;
     legend([aa,bb],'W, regularization','R, xcorr')
    set(gcf,'units','normalized')
    set(AXES,'units','normalized')
    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Traces and FullStackS
%     FF = figure('name','Traces','color',[1 1 1],'units','CENTIMETERS','position',[5 5 29.7 21.00]);
%     
%     AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 13 19],'nextplot','add','box','on');
%     AXES(2) = axes('parent',FF,'Units','CENTIMETERS','position',[16.25 1.25 13 19],'nextplot','add','box','on');
%     
%     fullStack_STp = Func2Plot(fullStack_ST);
%     t_st_P = Func2Plot(Stack_ST);
%     
%     plot(AXES(1),t_st_P,'color',[0 0 .8]);hold on;
%     plot(AXES(1),t_st_P(:,i_st),'color',[1 0 0]);hold on;
% 
%     plot(AXES(2),fullStack_STp,'color',[0 0 .8]);hold on;
%     plot(AXES(2),fullStack_STp(:,i_st),'color',[1 0 0]);hold on;
%     
%     title(AXES(1),['Structure-Tensor Patched Data ' filename])
%     title(AXES(2),['Fullstack ' filename])
%     
%     axis(AXES,'tight');
%     set(AXES,'ytick',1:40,'fontsize',12,'ylim',[0 41]);
%     
%     ylabel(AXES(1),'Patch');xlabel(AXES(1),'Sample')
%     ylabel(AXES(2),'Patch');xlabel(AXES(2),'Sample')
%     
%     if printing == 1
%         style = hgexport('factorystyle');
%         style.Bounds = 'tight';
%         hgexport(gcf,'-clipboard',style,'applystyle',true);
%         print('-dpng','-r100',fullfile(path,[filename '_Traces_FullStacks' '.png']))
%     end
    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Full Stack: XCorr _ XCorrWeighted _ MO 
%     clear AXES
%     FF = figure('name','Full Stack','color',[1 1 1],'units','CENTIMETERS','Position',[5 5 29.7 7]);
%     AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 27.5 4.5],'nextplot','add','box','on');
%     plot(AXES,fstack_st,'color',[1 0 0]);hold on;
%     plot(AXES,fstack_mov,'color',[0 .8 0]);hold on;
% %     legend(AXES,'XCorr','Grid Search Hyperboloid','location','northoutside','orientation','horizontal')
%     title(AXES,['Fullstacks ' filename]);
%     
%     set(AXES,'fontsize',12);
%     
%     axis(AXES,'tight');
%     ylabel(AXES,'Energy');xlabel(AXES,'Sample')
%     if printing == 1
%         style = hgexport('factorystyle');
%         style.Bounds = 'tight';
%         hgexport(gcf,'-clipboard',style,'applystyle',true);
%         print('-dpng',fullfile(path,[filename '_OptXCorrVSMO_FullStack' '.png']))
%     end

    
    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Moveouts: ST _ MO
    FF = figure('name','Moveouts 1','color',[1 1 1],'units','CENTIMETERS','position',[5 5 29.7 21]);
    AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 13 19],'nextplot','add','box','on');
    AXES(2) = axes('parent',FF,'Units','CENTIMETERS','position',[16.25 1.25 13 19],'nextplot','add','box','on');
    
    mo_st_P = Func2Plot(moveout_st);
    mo_mo_P = Func2Plot(moveout_mov);
    
    plot(AXES(1),(1:size(mo_st_P,1))*dt,mo_st_P,'color',[0 0 .8]);hold on;
    plot(AXES(1),(1:size(mo_st_P,1))*dt,mo_st_P(:,i_st),'color',[1 0 0]);
    
    plot(AXES(2),(1:size(mo_st_P,1))*dt,mo_mo_P,'color',[0 .8 0]);hold on;
    
    title(AXES(1),['Предложенный алгоритм' ])
    title(AXES(2),['Когерентное суммирование' ])
    
    set(AXES,'ytick',1:40,'fontsize',12,'units','normalized');
    set(gcf,'units','normalized');
    axis(AXES,'tight');
    ylabel(AXES(1),'Номер трассы');xlabel(AXES(1),'Время, с')
    ylabel(AXES(2),'Номер трассы');xlabel(AXES(2),'Время, с')
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dpng',fullfile(path,[filename '_Moveouts_ST_MO' '.png']))
    end
    
    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Travel Times: Hyper, K0
%     FF = figure('name','time shifts','color',[1 1 1],'units','CENTIMETERS','Position',[5 5 29.7 7+4.1664]);
%     AXES = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 27.5 4.5+4.1664],'nextplot','add','box','on');
% 
%     plot(AXES,nan,nan,'ok','markerfacecolor','none','markeredgecolor','none');
%     plot(AXES,correct,t_curves(correct,1),'ok','markerfacecolor','none','markeredgecolor',[1 0 0]);
%     plot(AXES,nan,nan,'ok','markerfacecolor','none','markeredgecolor','none');
%     plot(AXES,outlier,t_curves(outlier,1),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[1 0 0]);
%     plot(AXES,1:length(tshift_mov),tshift_mov,'color',[0 .8 0]);
%     legend(AXES,'Prominence:',...
%         num2str(prominence_st),...
%         '','Outlier','Grid Search Hyperboloid',...
%         'location','northoutside','orientation','horizontal')
%         grid(AXES,'on')
%         title(AXES,['Travel times ' filename]);
%         axis(AXES,'tight');
%         set(AXES,'xtick',1:40);
%         set(AXES,'fontsize',12,'xlim',[0 41]);
%         
%         
%         ylabel(AXES(1),'Time, sample');xlabel(AXES(1),'Patch')
%         
%         if printing == 1
%             style = hgexport('factorystyle');
%             style.Bounds = 'tight';
%             hgexport(gcf,'-clipboard',style,'applystyle',true);
%             print('-dpng',fullfile(path,[filename '_XCor_K0' '.png']))
%         end
        
        
        %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Travel Times: Hyper, K0 K1 K2 K3 K4
%     clear AXES
%     FF = figure('name','time shifts','color',[1 1 1],'units','CENTIMETERS','Position',[5 5 29.7 7+4.1664]);
%     AXES = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 27.5 4.5+4.1664],'nextplot','add','box','on');
%     plot(AXES,nan,nan,'ok','markerfacecolor','none','markeredgecolor','none');
%     plot(AXES,patchnum(Inlier(Patches(1),:)),t_curves(patchnum(Inlier(Patches(1),:)),1),'ok','markerfacecolor','none','markeredgecolor',[1 0 0]);
%     plot(AXES,patchnum(Inlier(Patches(2),:)),t_curves(patchnum(Inlier(Patches(2),:)),2),'ok','markerfacecolor','none','markeredgecolor',[0 0 1]);
%     plot(AXES,patchnum(Inlier(Patches(3),:)),t_curves(patchnum(Inlier(Patches(3),:)),3),'pk','markerfacecolor','none','markeredgecolor',[0 0 1]);
%     plot(AXES,patchnum(Inlier(Patches(4),:)),t_curves(patchnum(Inlier(Patches(4),:)),4),'ok','markerfacecolor','none','markeredgecolor',[0 0 0]);
%     plot(AXES,nan,nan,'ok','markerfacecolor','none','markeredgecolor','none');
%     plot(AXES,patchnum(OUTlier(1,:)),t_curves(patchnum(OUTlier(1,:)),1),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[1 0 0]);
%     plot(AXES,tshift_mov,'color',[0 .8 0]);
%     legend(AXES,'Prominence:',...
%         num2str(prominence_ST(1)),...
%         num2str(prominence_ST(2)),...
%         num2str(prominence_ST(3)),...
%         num2str(prominence_ST(4)),...
%         '','Outlier','XCorr Hyperboloid','Grid Search Hyperboloid',...
%         'location','northoutside','orientation','horizontal')
%     
%     plot(AXES(1),patchnum(OUTlier(Patches(2),:)),t_curves(patchnum(OUTlier(Patches(2),:)),2),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[0 0 .4]);
%     plot(AXES(1),patchnum(OUTlier(Patches(3),:)),t_curves(patchnum(OUTlier(Patches(3),:)),3),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[0 0 1]);
%     plot(AXES(1),patchnum(OUTlier(Patches(4),:)),t_curves(patchnum(OUTlier(Patches(4),:)),4),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[0 0 0]);
%        
%     grid(AXES,'on');axis(AXES,'tight');
%     title(AXES,['Travel times ' filename]);
%     
%     set(AXES,'xtick',1:40,'fontsize',12,'xlim',[0 41]);
%     
%     
%     ylabel(AXES(1),'Time, sample');xlabel(AXES(1),'Patch')
%     
%     if printing == 1
%         style = hgexport('factorystyle');
%         style.Bounds = 'tight';
%         hgexport(gcf,'-clipboard',style,'applystyle',true);
%         print('-dpng',fullfile(path,[filename '_XCor_bestfour' '.png']))
%     end
% correct = patchnum(Inlier(1,:));
%     outlier = patchnum(OUTlier(1,:));
    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Moveouts OptXCorr and K0
    FF = figure('name','Moveouts 2','units','pixels','color',[1 1 1],'position',[20 20 1152 648]);
    AXES(1) = axes('parent',FF,'Units','normalized','position',[.06 .1 .65 .87],'nextplot','add','box','on');
    AXES(2) = axes('parent',FF,'Units','normalized','position',[.78 .1 .18 .87],'nextplot','add','box','on');
    set(AXES,'fontsize',16)
    mo_st_P = Func2Plot(Stack_ST);    
    
    plot(AXES(1),(1:size(mo_st_P,1))*dt,mo_st_P,'color',[0 0 0],'linewidth',1.5);hold on;
    plot(AXES(1),(1:size(mo_st_P,1))*dt,mo_st_P(:,i_st),'color',[1 0 0],'linewidth',1.5);
%     title(AXES(1),['XCorr Moveout' filename]);
    
    
    plot(AXES(2),nan,nan,'ob','markerfacecolor','none','markersize',15,'markeredgecolor','none');
    plot(AXES(2),t_curves(correct,1)*dt,correct,'ob','markersize',15,'markerfacecolor','none');
    plot(AXES(2),nan,nan,'ob','markerfacecolor','none','markersize',15,'markeredgecolor','none');
    plot(AXES(2),t_curves(outlier,1)*dt,outlier,'xr','markersize',15,'markerfacecolor','none');
    H1 = plot(AXES(2),tshift_mov*dt,1:length(tshift_mov),'color',[0 .8 0]);
    
    F2PPeaksY = @(x) reshape([-.5+linspace(1,x,x); .5+linspace(1,x,x); nan(1,x)],[],1);
    F2PPeaksX = @(x) reshape([reshape(x,1,[]); reshape(x,1,[]); nan(1,length(x))],[],1);
    ManualPeaks = t_curves(:,1)+565;
%     plot(AXES(1),F2PPeaksX(ManualPeaks),F2PPeaksY(40),'b');
xxx = ones(40,1);
xxx(outlier)=0;
% t23  =t_curves(23);
% t_curves(23)=-.22/dt;
[~,k0] = max(abs(mo_st_P(:,i_st)));
k0=k0-10;
for k=1:length(t_curves)
    if (xxx(k))==0
        H2 = plot(AXES(1),(t_curves(k,1)+k0)*dt,k,'xr','markersize',10,'markerfacecolor','none');
    else
        H3 = plot(AXES(1),(t_curves(k,1)+k0)*dt,k,'ob','markersize',10,'markerfacecolor','none');
    end
end
set(gcf,'units','normalized')
    set(AXES,'units','normalized')
%     legend(AXES(2),' :',...
%         num2str(prominence_st),...
%         '','Отбраковано','Гиперболоид',...
%         'location','eastoutside','orientation','vertical')
        legend([H1;H2;H3],'Hyperbola','Outlier','',...
        'location','eastoutside','orientation','vertical')
    grid(AXES(2),'on')
%     title(AXES(2),['Travel times ' filename]);
%     ylabel(AXES(1),'Time, sample');xlabel(AXES(1),'Patch')
    set(AXES(2),'ygrid','on')


    axis(AXES,'tight');
    set(AXES,'ytick',1:2:40,'ylim',[0 41]);
    
    ylabel(AXES(1),'Patch');xlabel(AXES(1),'Time, s')
    ylabel(AXES(2),'Patch');xlabel(AXES(2),'Time, s')
    
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dpng',fullfile(path,[filename '_OptXCorrMoveout_TravelTimes' '.png']))
    end
    
    %% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Moveouts OptXCorr and K0 K1 K2 K3
%     FF = figure('name','Moveouts 2','color',[1 1 1],'units','CENTIMETERS','position',[5 5 29.7 21.00]);
%     AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 13 19],'nextplot','add','box','on');
%     AXES(2) = axes('parent',FF,'Units','CENTIMETERS','position',[16.25 1.25 13 19],'nextplot','add','box','on');
%     
%     mo_st_P = Func2Plot(moveout_st);    
%     
%     plot(AXES(1),mo_st_P,'color',[0 0 .8]);hold on;
%     plot(AXES(1),mo_st_P(:,i_st),'color',[1 0 0]);
%     title(AXES(1),['XCorr Moveout ' filename]);
%     
%     
%     
%     plot(AXES(2),nan,nan,'ok','markerfacecolor','none','markeredgecolor','none');
%     plot(AXES(2),t_curves(patchnum(Inlier(Patches(1),:)),1),patchnum(Inlier(Patches(1),:)),'ok','markerfacecolor','none','markeredgecolor',[1 0 0]);
%     plot(AXES(2),t_curves(patchnum(Inlier(Patches(2),:)),2),patchnum(Inlier(Patches(2),:)),'ok','markerfacecolor','none','markeredgecolor',[0 0 1]);
%     plot(AXES(2),t_curves(patchnum(Inlier(Patches(3),:)),3),patchnum(Inlier(Patches(3),:)),'pk','markerfacecolor','none','markeredgecolor',[0 0 1]);
%     plot(AXES(2),t_curves(patchnum(Inlier(Patches(4),:)),4),patchnum(Inlier(Patches(4),:)),'ok','markerfacecolor','none','markeredgecolor',[0 0 0]);
%     plot(AXES(2),nan,nan,'ok','markerfacecolor','none','markeredgecolor','none');
%     plot(AXES(2),t_curves(patchnum(OUTlier(1,:)),1),patchnum(OUTlier(1,:)),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[1 0 0]);
%     plot(AXES(2),tshift_mov,1:40,'color',[0 .8 0]);
%     legend(AXES(2),'Prominence:',...
%         num2str(prominence_ST(1)),...
%         num2str(prominence_ST(2)),...
%         num2str(prominence_ST(3)),...
%         num2str(prominence_ST(4)),...
%         '','Outlier','XCorr','Grid Search Hyperboloid',...
%         'location','eastoutside','orientation','vertical')
%     
%     plot(AXES(2),t_curves(patchnum(OUTlier(Patches(2),:)),2),patchnum(OUTlier(Patches(2),:)),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[0 0 .4]);
%     plot(AXES(2),t_curves(patchnum(OUTlier(Patches(3),:)),3),patchnum(OUTlier(Patches(3),:)),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[0 0 1]);
%     plot(AXES(2),t_curves(patchnum(OUTlier(Patches(4),:)),4),patchnum(OUTlier(Patches(4),:)),'xk','markersize',10,'markerfacecolor','none','markeredgecolor',[0 0 0]);
%        
%     grid(AXES(2),'on');axis(AXES,'tight');
%     title(AXES(2),['Travel times ' filename]);
%     
%     set(AXES,'ytick',1:40,'fontsize',12,'ylim',[0 41]);
%     ylabel(AXES(1),'Patch');xlabel(AXES(1),'Sample')
%     ylabel(AXES(2),'Time, sample');xlabel(AXES(2),'Patch')
%         if printing == 1
%         style = hgexport('factorystyle');
%         style.Bounds = 'tight';
%         hgexport(gcf,'-clipboard',style,'applystyle',true);
%         print('-dpng',fullfile(path,[filename '_OptXCorrMoveout_TravelTimesbestfour' '.png']))
%     end
end