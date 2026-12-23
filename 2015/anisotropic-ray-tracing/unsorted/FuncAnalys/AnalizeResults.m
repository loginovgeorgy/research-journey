%
clear all;close all;
S=load('SA_300_separate.mat');
NSx=size(S.Model.SX,1);
NSy=size(S.Model.SX,2);
NRe=S.IterNum;

ixSouInt=1:NSx;
iySouInt=1:NSy;
iReInt=1:NRe;
% ixSouInt=16;
% iySouInt=5;
% iReInt=1:NRe;

x=S.Model.SX(1,:);
y=S.Model.SY(:,1);
SelectedLoc=S.tempSou(:,ixSouInt,iySouInt,iReInt);
SelectedStartLoc=S.tempSX0(:,ixSouInt,iySouInt,iReInt);
SelectedFval=S.tempFval(ixSouInt,iySouInt,iReInt)*1000;
SelectedEvents=[reshape(S.Model.SX(ixSouInt,iySouInt),1,[]);...
    reshape(S.Model.SY(ixSouInt,iySouInt),1,[]);...
    reshape(S.Model.SZ(ixSouInt,iySouInt),1,[])-.5];
XX=S.Model.SX(ixSouInt,iySouInt);
YY=S.Model.SY(ixSouInt,iySouInt);

STD=squeeze(mean(std(SelectedLoc,1,4),1));
Fval=max(SelectedFval,[],3);
% %% локации
tempSou=reshape(SelectedLoc,3,[]);
tempSouX0=reshape(SelectedLoc,3,[]);
subplot(131)
plot3(S.Model.Reciever(:,1),S.Model.Reciever(:,2),S.Model.Reciever(:,3),...
    '^k','markerfacecolor','k','markersize',15);hold on;
plot3(tempSou(1,:),tempSou(2,:),tempSou(3,:),'ob')%%
plot3(tempSouX0(1,:),tempSouX0(2,:),tempSouX0(3,:)+.5,'og')%%
plot3(SelectedEvents(1,:),SelectedEvents(2,:),SelectedEvents(3,:),'or')%%
set(gca,'xtick',x,'ytick',y,'xticklabel',1:(NSy),'yticklabel',1:(NSx))
axis equal tight
xlabel('X, км')
ylabel('Y, км')
zlabel('Z, км')
view(-35,36)

%% STD
% интерполяция для более гладкого рисунка
NumS2=400;
Yq=linspace(min(YY(:)),max(YY(:)),NumS2);
[Xq1,Yq1]=meshgrid(min(YY(:)):(Yq(2)-Yq(1))*.4:max(XX(:)),Yq);

%% отрисовка
Kr=1000; % множитель из км в м для стд источников

Sig1 = interp2(XX,YY,STD,Xq1,Yq1)*Kr; % 1000 - чтобы было в метрах;
Fval1 = interp2(XX,YY,Fval,Xq1,Yq1); 

Xq=reshape(Xq1(~isnan(Sig1)),NumS2,[]);
Yq=reshape(Yq1(~isnan(Sig1)),NumS2,[]);
Sig2=reshape(Sig1(~isnan(Sig1)),NumS2,[]);
Fval2=reshape(Fval1(~isnan(Sig1)),NumS2,[]);

maxS=max(Sig2(:));
minS=min(Sig2(:));

subplot(132)
% surf(Xq,Yq,zeros(size(Xq))+min(S.Model.Reciever(:,3)),Sig2,'edgecolor','none');hold on;
surf(Xq,Yq,Sig2,Sig2,'edgecolor','none');hold on;
plot3(S.Model.Reciever(:,1),S.Model.Reciever(:,2),S.Model.Reciever(:,3),'^k','markerfacecolor','k','markersize',15);
plot([min(Xq(:)) min(Xq(:)) max(Xq(:)) max(Xq(:)) min(Xq(:))],...
    [min(Yq(:)) max(Yq(:)) max(Yq(:)) min(Yq(:)) min(Yq(:))],'k')
Ac=gray;
colormap(gca,flipud(Ac));
caxis(gca,[minS maxS]);
axis equal tight
set(gcf,'color',[1 1 1]);
xlabel('X, км')
ylabel('Y, км')
zlabel('Z, км')

view(0,90)
h = colorbar;
ylabel(h, 'Среднеквадратическое отклонение, м')
set(gca,'fontsize',10)


subplot(133)
% surf(Xq,Yq,zeros(size(Xq))+min(S.Model.Reciever(:,3)),Fval2,'edgecolor','none');hold on;
surf(Xq,Yq,Fval2,Fval2,'edgecolor','none');hold on;
plot3(S.Model.Reciever(:,1),S.Model.Reciever(:,2),S.Model.Reciever(:,3),'^k','markerfacecolor','k','markersize',15);
plot([min(Xq(:)) min(Xq(:)) max(Xq(:)) max(Xq(:)) min(Xq(:))],...
    [min(Yq(:)) max(Yq(:)) max(Yq(:)) min(Yq(:)) min(Yq(:))],'k')

Ac=gray;
colormap(gca,flipud(Ac));
% caxis(gca,[min() maxS]);
axis equal tight
set(gcf,'color',[1 1 1]);
xlabel('X, км')
ylabel('Y, км')
zlabel('Z, км')

view(0,90)
h = colorbar;
ylabel(h, 'Невязка, с')
set(gca,'fontsize',10)

