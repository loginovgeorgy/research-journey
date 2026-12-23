function A_PlotStensorResults(f,nt,nx,ny,StackS,StackM,lambda1,lambda2,lambda3,var,title5,varb,SPlane,dt)

setxlim = 'set(AXES(5),''xlim'',varb+[-2*varb/3 2*varb/3])';
if nargin<6 || isempty(StackM)
    StackM = nan(size(StackS));
end
if nargin<7 || isempty(lambda1)
    lambda1 = nan(size(lambda1));
end
if nargin<8 || isempty(lambda2)
    lambda2 = nan(size(StackS));
end
if nargin<9 || isempty(lambda3)
    lambda3 = nan(size(StackS));
end
if nargin<10 || isempty(var)
    var = nan(size(StackS));
    setxlim = '';
end
if nargin<11 || isempty(title5)
    title5 = '';
end
if nargin<12 || isempty(varb)
    varb = nan;
    setxlim = '';
end

screensize = get(0,'screensize');
screensize = [screensize(3) screensize(4) screensize(3) screensize(4)];
% figure('color',[1 1 1],'position',[9 66 1907 911]);
% AXES(1) = axes('Units','Pixels','position',[80 80 800 800],'nextplot','add');
% AXES(2) = axes('Units','Pixels','position',[900 80 240 800],'nextplot','add');
% AXES(3) = axes('Units','Pixels','position',[1150 80 240 800],'nextplot','add');
% AXES(4) = axes('Units','Pixels','position',[1400 80 240 800],'nextplot','add');
% AXES(5) = axes('Units','Pixels','position',[1650 80 240 800],'nextplot','add');

figure('color',[1 1 1],'position',[.0047 .0611 .9932 .8435].*screensize);
AXES(1) = axes('Units','Pixels','position',[.0417 .0741 .40 .73].*screensize,'nextplot','add');
AXES(2) = axes('Units','Pixels','position',[.4688 .0741 .11 .73].*screensize,'nextplot','add');
AXES(3) = axes('Units','Pixels','position',[.5990 .0741 .11 .73].*screensize,'nextplot','add');
AXES(4) = axes('Units','Pixels','position',[.7292 .0741 .11 .73].*screensize,'nextplot','add');
AXES(5) = axes('Units','Pixels','position',[.8594 .0741 .11 .73].*screensize,'nextplot','add');

f_plot = reshape(f,nt,[]);
f_plot = f_plot./repmat(max(abs(f_plot)),size(f_plot,1),1);
imagesc((1:nx*ny),1:nt,f_plot,'Parent',AXES(1)); colormap(gray);hold on
if nargin>12 && ~isempty(SPlane)
    for k = [256+[-64 -32 0 32 64]]%1:32:nt
       plot(AXES(1),1:nx*ny,(SPlane(k,:) + k*dt),'Color',[0 0 1],'linewidth',2)
    end
end
lmid = (nx/2);
a1xtick = (lmid:2*lmid:((nx*ny-1)));
set(AXES(1),'xtick',a1xtick,'xticklabel',1:ny)

plot(AXES(2),StackS,1:nt,'Color',[0 0 1],'linewidth',6,'marker','none');hold on;
plot(AXES(2),StackM,1:nt,'Color',[0 1 0],'linewidth',4,'marker','none');hold on;
plot(AXES(3),lambda1,1:nt,'Color',[0 0 1],'linewidth',2);hold on;
plot(AXES(4),lambda2,1:nt,'Color',[0 0 1],'linewidth',2);hold on;
plot(AXES(4),lambda3,1:nt,'Color',[1 0 0],'linewidth',2);hold on;
plot(AXES(5),var,1:nt,'Color',[0 0 1],'linewidth',2);hold on;
plot(AXES(5),varb*[1 1],[1 nt],'Color',[1 0 0],'linewidth',2);hold on;
axis(AXES,'tight')

set(AXES,'ydir','normal','fontsize',15,'ylim',[1 nt])
set(AXES(2:end),'Xgrid','on','Ygrid','on')
% set(AXES(2:end),'ytick',1:16:nt,'yticklabel',[],'Xgrid','on','Ygrid','on')
set(AXES(2:end),'Xgrid','on','Ygrid','on')
eval(setxlim);

xlabel(AXES(1),'Patch line');
ylabel(AXES(1),'Sample')
title(AXES(1),'Image')
title(AXES(2),'Stack')
title(AXES(3),'\lambda_1')
title(AXES(4),'\lambda_2, \lambda_3')
title(AXES(5),title5);