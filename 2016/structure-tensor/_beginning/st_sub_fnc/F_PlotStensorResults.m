function F_PlotStensorResults(f,nt,nx,ny,dt,StackS,StackM,Time0,TimeST,lambda1,lambda2,lambda3,SPlane,Stackst2,velxy)

% figure('units','centimeters','color',[1 1 1],'position',[0 0 28.68 19]);
figure('units','centimeters','color',[1 1 1],'position',[0 0 28.68 19]);
set(gcf,'units','normalized');
AXES(1) = axes('Units','normalized','position',[.06 .08 .5 .87],'nextplot','add','box','on');

AXES(2) = axes('Units','normalized','position',[.57 .08 .205 .87],...
    'nextplot','add','box','on','xtick',[],'yticklabel',[]);
AXES(3) = axes('Units','normalized','position',[.785 .08 .205 .87],...
    'nextplot','add','box','on','xtick',[],'yticklabel',[]);
set(gcf,'units','pixels')
set(AXES,'units','pixels')

sif = get(gcf,'position');si2 = get(AXES(2),'position');
si3 = get(AXES(3),'position');desi = si3-si2;
AXES(4) = axes('Units','pixels','position',si3+desi,...
    'nextplot','add','box','on','xtick',[],'yticklabel',[]);
set(gcf,'position',sif+[0 0 desi(1) 0])
set(AXES,'fontname','Arial','fontsize',16)
title(AXES(4),'\lambda_2, \lambda_3')

sif = get(gcf,'position');si3 = get(AXES(3),'position');
si4 = get(AXES(4),'position');desi = si4-si3;
AXES(5) = axes('Units','pixels','position',si4+desi,...
    'nextplot','add','box','on','xtick',[],'yticklabel',[]);
set(gcf,'position',sif+[0 0 desi(1) 0])
set(AXES,'fontname','Arial','fontsize',16)
title(AXES(5),'V_{xy}')

% ylabel(AXES(1),'Время, с')
% xlabel(AXES(1),'Линия группы')
% title(AXES(1),'Сейсмограмма')
% title(AXES(2),'Суммотрасса')
ylabel(AXES(1),'Time, s')
xlabel(AXES(1),'Patch Line')
title(AXES(1),'Data')
title(AXES(2),'Stack')
title(AXES(3),'\lambda_1')
% title(AXES(3),'V_{xy}')
%%
% AXES(3) = axes('Units','Pixels','position',[.8594 .0741 .11 .73].*screensize,'nextplot','add');

f_plot = reshape(f,nt,[]);
f_plot = f_plot./repmat(max(abs(f_plot)),size(f_plot,1),1);
imagesc((1:nx*ny),((1:nt)-1)*dt,f_plot,'Parent',AXES(1)); colormap(gray);hold on
if ~isempty(SPlane)
    for k = 256+[-128 -64 0 64 128]%1:32:nt
       plot(AXES(1),1:nx*ny,(SPlane(k,:) + (k-1)*dt),'Color',[0 0 1],'linewidth',2)
    end
end
plot(AXES(1),[nx nx]+.5,[0 nt-1]*dt,'k','linewidth',2);
plot(AXES(1),2*[nx nx]+.5,[0 nt-1]*dt,'k','linewidth',2);
plot(AXES(1),3*[nx nx]+.5,[0 nt-1]*dt,'k','linewidth',2);
H0 = plot(nan,nan,'color',[1 1 1]);
H2 = plot(AXES(1),1:nx*ny,TimeST,'Color',[0 0 .8],'linewidth',6,'visible','off');
H1 = plot(AXES(1),1:nx*ny,Time0,'Color',[0 .8 0],'linewidth',4);
% lg = legend([H0,H1,H2],'Плоскость годографа','С модельной нормалью','С рассчитанной нормалью','Location','none');
lg = legend([H0,H1,H2],'Traveltime surface','Model','Calculated','Location','none');
plot(AXES(2),StackS,(1:nt)*dt,'Color',[0 0 .8],'linewidth',6,'marker','none');hold on;

plot(AXES(2),StackM,(1:nt)*dt,'Color',[0 .8 0],'linewidth',4,'marker','none');hold on;
plot(AXES(3),lambda1,(1:nt)*dt,'Color',[0 0 1],'linewidth',4);hold on;
if ~isempty(AXES(4))
    plot(AXES(4),lambda2,(1:nt)*dt,'Color',[0 0 .8],'linewidth',4);hold on;
    plot(AXES(4),lambda3,(1:nt)*dt,'Color',[.8 0 0],'linewidth',4);hold on;
end
if ~isempty(AXES(5))
    plot(AXES(2),Stackst2,(1:nt)*dt,'Color',[.8 0 0],'linewidth',3,'marker','none');hold on;
    plot(AXES(5),velxy,(1:nt)*dt,'Color',[0 0 .8],'linewidth',4);hold on;
    plot(AXES(5),[3000 3000],[0 nt-1]*dt,'Color',[1 0 0],'linewidth',4);hold on;
    
    xlabel('m/s')
end
axis(AXES,'tight')
lmid = (nx/2);
a1xtick = (lmid:2*lmid:((nx*ny-1)));
set(AXES(1),'xtick',a1xtick,'xticklabel',1:ny)
a1ytick = get(gca,'ytick');
set(AXES,'ytick',a1ytick)
if ~isempty(AXES(5))
    set(AXES(5),'xlim',[100 6000],'xtick',[1000 3000])
end
for k = 2:length(AXES)
    grid(AXES(k),'on');
end
% grid(AXES(4),'on');
set(lg,'position',[0.0883 0.1237 0.2608 0.0995])
% 
% set(AXES,'ydir','normal','fontsize',15,'ylim',[1 nt]);
% set(AXES(2:end),'Xgrid','on','Ygrid','on');
% set(AXES(2:end),'ytick',1:16:nt,'yticklabel',[],'Xgrid','on','Ygrid','on')
% set(AXES(2:4),'xticklabel',[])
% % eval(setxlim);
% set(AXES(2),'xlim',[-48 48])
% 
% 
% xlabel(AXES(1),'Patch line');
% % xlabel(AXES(4),'V, km/s');
% ylabel(AXES(1),'Time, s')
% title(AXES(1),'Image')
% title(AXES(2),'Stack')
% title(AXES(3),'\lambda_1')
% title(AXES(4),'\lambda_2, \lambda_3')
% % title(AXES(4),'V_{xy}, km/s');
% 
% % title(AXES(4),title5);