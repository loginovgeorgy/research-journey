clear variables;close all;
% files = {'2514';'2517';'7200';'2436';'2836';'821';};
files = {'2436'};
printing = 1;
path = 'Figures';
for k = 1
    close all;
    filename = files{k};
    
    load(['Stacks_' filename '.mat']);
    
    %%%%%%%%%%%%% XCORR %%%%%%%%%%%%%
    [Ns, Np] = size(Stack_ST);
    [time_shift_ST, prominence_ST, tracesMov_ST, fullStack_ST] = F_CrossCorrelations(Stack_ST);
    
    [prominence_st1,i_st] = max(prominence_ST);
    tmp = [(1:40)' prominence_ST];
    tmp = flipud(sortrows(tmp,2));
    I_curve = tmp(1:3,1);
    t_curves = time_shift_ST(:,I_curve);
    
    i_st = tmp(2);
    
        
    tshift_st1 = time_shift_ST(i_st,:);
    tshift_mov = triggerST.iTau0;
    
    
    x = triggerST.PatchXYZ(1,:);y = triggerST.PatchXYZ(2,:);z = triggerST.PatchXYZ(3,:);
    
    tshift_st1 = round(tshift_st1 - min(tshift_st1(:)));
    tshift_mov = round((tshift_mov - min(tshift_mov))/.002);
    
    tshift_st2 = F_FitShifts(x,y,z,tshift_st1);
    tshift_st2 = round(tshift_st2 - min(tshift_st2(:)));    
    
    moveout_st1 = squeeze(tracesMov_ST(:,:,i_st));
    fstack_st1 = fullStack_ST(:,i_st);
    
    [prominence_st2,moveout_st2, fstack_st2] = F_getProminence(Stack_ST,tshift_st2,501);
    
    [prominence_mov,moveout_mov, fstack_mov] = F_getProminence(Stack_MO,tshift_mov,501);
    

    %%%%%%%%%%%%% PLOTTING %%%%%%%%%%%%%
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% time_shifts and stack
    FF = figure('name','time shifts','color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
    uicontrol('parent',FF,'style','text','string',['Figure 4 ' filename],'units','normalized','position',...
        [.4 .95 .2 .05],'backgroundcolor',[1 1 1],'fontsize',18)
%     subplot(211)
    plot(t_curves,'color',[0 0 .8]);hold on;axis tight;set(gca,'xtick',1:40);
%     plot(tshift_st2,'color',[1 0 0]);hold on;
%     plot(tshift_mov,'color',[0 .8 0]);hold on;
%     title('Time shifts by Structure Tensor');
%     legend('XCorr','Optimized','grid search')
    
%     subplot(212)
%     
%     plot(fstack_st1,'color',[0 0 .8]);hold on;
%     plot(fstack_st2,'color',[1 0 0]);hold on;
%     plot(fstack_mov,'color',[0 .8 0]);hold on;
%     title('Fullstack');axis tight;
%     legend('XCorr','Optimized','grid search')
%     
%     if printing == 1
%         style = hgexport('factorystyle');
%         style.Bounds = 'tight';
%         hgexport(gcf,'-clipboard',style,'applystyle',true);
%         print('-dbitmap',fullfile(path,[filename '_4_TimeShifts' '.jpg']))
%     end
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Traces
    FF = figure('name','Traces','color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
    uicontrol('parent',FF,'style','text','string',['Figure 1 ' filename],'units','normalized','position',...
        [.4 .95 .2 .05],'backgroundcolor',[1 1 1],'fontsize',18)
%     t_st_P = Stack_ST./max(abs(Stack_ST(:)))/1.5;
%     t_mo_P = Stack_MO./max(abs(Stack_MO(:)))/1.5;

    
    t_st_P = Stack_ST./repmat(max(abs(Stack_ST)),size(Stack_ST,1),1)/2;
    t_mo_P = Stack_MO./repmat(max(abs(Stack_MO)),size(Stack_MO,1),1)/2;
    
    
    t_st_P = t_st_P + repmat(1:size(t_st_P,2),size(t_st_P,1),1);
    t_mo_P = t_mo_P + repmat(1:size(t_mo_P,2),size(t_mo_P,1),1);
    
    subplot(121)
    plot(t_st_P,'color',[0 0 .8]);hold on;
    set(gca,'ytick',1:40)
    title('Patched data by Structure Tensor')
    axis tight;
    subplot(122)
    plot(t_mo_P,'color',[0 .8 0]);hold on;
    set(gca,'ytick',1:40)
    title('Patched data by Grid Search')
    axis tight;
    
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dbitmap',fullfile(path,[filename '_1_Data' '.jpg']))
    end
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Stacks
    FF = figure('name','Stacks','color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
    uicontrol('parent',FF,'style','text','string',['Figure 2 ' filename],'units','normalized','position',...
        [.4 .95 .2 .05],'backgroundcolor',[1 1 1],'fontsize',18)

    straces_ST_P = fullStack_ST./repmat(max(abs(fullStack_ST)),size(fullStack_ST,1),1)/2;
%     straces_ST_P = straces_ST./max(abs(straces_ST(:)))/1.5;
    
    straces_ST_P = straces_ST_P + repmat(1:size(straces_ST_P,2),size(straces_ST_P,1),1);
    subplot(1,3,[1 2])
    plot(straces_ST_P,'color',[0 0 .8]);hold on;
    plot(straces_ST_P(:,i_st),'color',[1 0 0]);hold on;
     
    set(gca,'ytick',1:40);axis tight;
    title('Stacks by Structure Tensor')
    
    subplot(1,3,3)
    plot(prominence_ST,1:40,'color',[0 0 .8]);hold on;
    plot(prominence_ST(i_st),i_st,'ob','markerfacecolor',[1 0 0],'markeredgecolor',[1 0 0]);
    set(gca,'ytick',1:40);axis tight;grid on;
    title('Prominence')
    
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dbitmap',fullfile(path,[filename '_2_Stacks' '.jpg']))
    end
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Moveouts 1
    FF = figure('name','Moveouts 1','color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
    uicontrol('parent',FF,'style','text','string',['Figure 3 ' filename],'units','normalized','position',...
        [.4 .95 .2 .05],'backgroundcolor',[1 1 1],'fontsize',18)
    % mo_fo_P = moveout_fo./max(abs(moveout_fo(:)))/2;
    % mo_pr_P = moveout_pr./max(abs(moveout_pr(:)))/2;
    % mo_em_P = moveout_em./max(abs(moveout_em(:)))/2;

%     mo_st_P = moveout_st./max(abs(moveout_st(:)))/1.5;
%     mo_mo_P = moveout_mo./max(abs(moveout_mo(:)))/1.5;
    
    mo_st_P = moveout_st1./repmat(max(abs(moveout_st1)),size(moveout_st1,1),1)/2;
    mo_mo_P = moveout_mov./repmat(max(abs(moveout_mov)),size(moveout_mov,1),1)/2;
    
    
    mo_st_P = mo_st_P + repmat(1:size(mo_st_P,2),size(mo_st_P,1),1);
    mo_mo_P = mo_mo_P + repmat(1:size(mo_mo_P,2),size(mo_mo_P,1),1);
    
    subplot(121)
    plot(mo_st_P,'color',[0 0 .8]);hold on;
    plot(mo_st_P(:,i_st),'color',[1 0 0]);
    set(gca,'ytick',1:40)
    title('XCorr moveout by Structure Tensor')
    axis tight;
    subplot(122)
    plot(mo_mo_P,'color',[0 .8 0]);hold on;
    set(gca,'ytick',1:40)
    title('Moveout by grid search')
    axis tight;
    
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dbitmap',fullfile(path,[filename '_3_Moveout1' '.jpg']))
    end
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% time_shifts and stack
    FF = figure('name','time shifts','color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
    uicontrol('parent',FF,'style','text','string',['Figure 4 ' filename],'units','normalized','position',...
        [.4 .95 .2 .05],'backgroundcolor',[1 1 1],'fontsize',18)
    subplot(211)
    plot(tshift_st1,'color',[0 0 .8]);hold on;
    plot(tshift_st2,'color',[1 0 0]);hold on;
    plot(tshift_mov,'color',[0 .8 0]);hold on;
    title('Time shifts by Structure Tensor');axis tight;set(gca,'xtick',1:40);
    legend('XCorr','Optimized','grid search')
    
    subplot(212)
    
    plot(fstack_st1,'color',[0 0 .8]);hold on;
    plot(fstack_st2,'color',[1 0 0]);hold on;
    plot(fstack_mov,'color',[0 .8 0]);hold on;
    title('Fullstack');axis tight;
    legend('XCorr','Optimized','grid search')
    
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dbitmap',fullfile(path,[filename '_4_TimeShifts' '.jpg']))
    end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Moveouts 2
    FF = figure('name','Moveouts 2','color',[1 1 1],'units','CENTIMETERS','position',[5 5 27.517 19.05]);
    uicontrol('parent',FF,'style','text','string',['Figure 5 ' filename],'units','normalized','position',...
        [.4 .95 .2 .05],'backgroundcolor',[1 1 1],'fontsize',18)
    
%     mo_st_P = moveout_st2./max(abs(moveout_st2(:)))/1.5;
    mo_st_P = moveout_st2./repmat(max(abs(moveout_st2)),size(moveout_st2,1),1)/2;
    
    mo_st_P = mo_st_P + repmat(1:size(mo_st_P,2),size(mo_st_P,1),1);    
    
    subplot(121)
    plot(mo_st_P,'color',[0 0 .8]);hold on;
    plot(mo_st_P(:,i_st),'color',[1 0 0]);
    set(gca,'ytick',1:40);title('Otimized moveout by Structure Tensor');axis tight;
    
    subplot(122)
    plot(mo_mo_P,'color',[0 .8 0]);hold on;
    set(gca,'ytick',1:40);title('Moveout by grid search');axis tight;
    
    if printing == 1
        style = hgexport('factorystyle');
        style.Bounds = 'tight';
        hgexport(gcf,'-clipboard',style,'applystyle',true);
        print('-dbitmap',fullfile(path,[filename '_5_Hyper_Moveout' '.jpg']))
    end
    
end