function A_PlotSlowness(PartialStack,dataPatch)
filename = dataPatch.header.fileNameInput;

xRec = PartialStack.receiverCoordinates;
xRec = reshape([reshape(xRec,PartialStack.nx,[]);nan(1,PartialStack.ny*PartialStack.np*3)],[],3);

Outliers = PartialStack.Outliers(:,1);
FF = figure('name','Moveouts 1','color',[1 1 1],'units','CENTIMETERS','position',[5 5 29.7 15]);
AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 13 13],'nextplot','add','box','on');
AXES(2) = axes('parent',FF,'Units','CENTIMETERS','position',[16.25 1.25 13 13],'nextplot','add','box','on');
set(AXES,'Units','normalized')
Func2Plot = @(x) repmat(1:size(x,2),size(x,1),1) + x./repmat(max(abs(x)),size(x,1),1)/2;

px = dataPatch.slowness(1,:);
py = dataPatch.slowness(2,:);
pcx = PartialStack.PatchCenter(:,1);
pcy = PartialStack.PatchCenter(:,2);

trace2plot = Func2Plot(PartialStack.PartialStack);
plot(AXES(1),1:PartialStack.nt,trace2plot,'k')
ind = find(Outliers == 1);
if ~isempty(ind)
    plot(AXES(1),1:PartialStack.nt,trace2plot(:,ind),'b')
end


[~, l] = max(PartialStack.fullStack(:,1));
ydata = 1:PartialStack.np;
xdata = l+dataPatch.RelativeTravelTimes(:)-PartialStack.sampleFlatten;
xdata(Outliers) = nan;ydata(Outliers) = nan;
plot(AXES(1),xdata,ydata,'-pr','markersize',5)

% ydata = 1:PartialStack.np;
% xdata = l + PartialStack.PatchedHyperboloid - PartialStack.sampleFlatten;
% plot(AXES(1),xdata,ydata,'-pb','markersize',5)
% r = max(sqrt(px.^2 + py.^2));
% scale_factor = .4/r/r;

ydata = 1:PartialStack.np;
xdata = l + PartialStack.Tau(:,1) - PartialStack.sampleFlatten;
plot(AXES(1),xdata,ydata,'-pg','markersize',5)
r = max(sqrt(px.^2 + py.^2));
scale_factor = .4/r/r;

quiver(pcx,pcy,...
    reshape(px,[],1)*scale_factor,reshape(py,[],1)*scale_factor,'k','parent',AXES(2),'AutoScale','off');
quiver(pcx(Outliers),pcy(Outliers),...
    reshape(px(Outliers),[],1)*scale_factor,reshape(py(Outliers),[],1)*scale_factor,'b','parent',AXES(2),'AutoScale','off');

% plot(AXES(2),PartialStack.eventCoordinates(1),PartialStack.eventCoordinates(2),'pr')
plot(AXES(2),xRec(:,1),xRec(:,2),'color',[.4 .4 .4]);

for jp = 1:PartialStack.np    
    text(PartialStack.PatchCenter(jp,1),PartialStack.PatchCenter(jp,2),num2str(jp),'parent',AXES(2));
end

axis(AXES,'tight');
grid(AXES(2),'on');
set(AXES(1),'ydir','normal',...
    'ylim',[0 PartialStack.np+1],'ytick',1:PartialStack.np,...
    'xlim',[1 PartialStack.nt],'fontsize',12);

ylabel(AXES(1),'Sample');xlabel(AXES(1),'Patch')
ylabel(AXES(2),'Y');xlabel(AXES(2),'X')

title(AXES(1),[filename ' Partial Stacks'])
title(AXES(2),[filename ' Slowness Direcions'])
legend(AXES(2));
end