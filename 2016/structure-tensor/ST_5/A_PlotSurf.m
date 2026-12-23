function oind = A_PlotSurf(PartialStack,dataPatch)
filename = dataPatch.header.fileNameInput;

xRec = PartialStack.receiverCoordinates;
xRec = reshape([reshape(xRec,PartialStack.nx,[]);nan(1,PartialStack.ny*PartialStack.np*3)],[],3);


FF = figure('name','Moveouts 1','color',[1 1 1],'units','CENTIMETERS','position',[5 5 29.7 15]);
AXES(1) = axes('parent',FF,'Units','CENTIMETERS','position',[1.75 1.25 13 13],'nextplot','add','box','on');
AXES(2) = axes('parent',FF,'Units','CENTIMETERS','position',[16.25 1.25 13 13],'nextplot','add','box','on');
set(AXES,'Units','normalized')

tracesnp = 1:40;

ind = find(dataPatch.qualityIndicatorO == 0);
tracesnp = tracesnp(ind);
x1 = PartialStack.PatchCenter(ind,1);
y1 = PartialStack.PatchCenter(ind,2);

x2 = x1;y2 = y1;
% x2 = PartialStack.receiverCoordinates(:,1);
% y2 = PartialStack.receiverCoordinates(:,2);
xlin2 = linspace(min(x2),max(x2),30);
ylin2 = linspace(min(y2),max(y2),30);
[X2,Y2] = meshgrid(xlin2,ylin2);


z2 = reshape(dataPatch.RelativeTravelTimes(ind),[],1);
% z2 = reshape(PartialStack.Tau(ind,1),[],1);
% z2 = reshape(PartialStack.eventDetectionTime,[],1);
Z2 = griddata(x2,y2,z2,X2,Y2,'cubic');

z1 = reshape(dataPatch.patchAmplitude(ind),[],1);
oind = find(abs(z1) > 4*median(abs(z1)));
x1(oind) = [];y1(oind) = [];z1(oind) = [];
xlin1=linspace(min(x1),max(x1),30);
ylin1=linspace(min(y1),max(y1),30);
[X1,Y1]=meshgrid(xlin1,ylin1);

oind = {tracesnp(oind)};
Z1=griddata(x1,y1,z1,X1,Y1,'cubic');


contourf(AXES(1),X1,Y1,Z1); % interpolated
contourf(AXES(2),X2,Y2,Z2); % interpolated
colormap(AXES(1),seismic)
colormap(AXES(2),hsv)

for jp = 1:PartialStack.np    
    text(PartialStack.PatchCenter(jp,1),PartialStack.PatchCenter(jp,2),num2str(jp),'parent',AXES(1));
    text(PartialStack.PatchCenter(jp,1),PartialStack.PatchCenter(jp,2),num2str(jp),'parent',AXES(2));
end

plot(AXES(1),PartialStack.eventCoordinates(1),PartialStack.eventCoordinates(2),'pr')
plot(AXES(2),PartialStack.eventCoordinates(1),PartialStack.eventCoordinates(2),'pr')

plot(AXES(1),xRec(:,1),xRec(:,2),'color',[.4 .4 .4]);

% plot(AXES(1),PartialStack.eventCoordinates(1),PartialStack.eventCoordinates(2),'pr')

axis(AXES,'tight');
grid(AXES(1),'on');
grid(AXES(2),'on');
set(AXES,'fontsize',12);

ylabel(AXES(1),'Y');xlabel(AXES(1),'X')
ylabel(AXES(2),'Y');xlabel(AXES(2),'X')

title(AXES(1),[filename ' Amplitudes'])
title(AXES(2),[filename ' Times'])
legend(AXES(2))
end