clear variables;close all
% % % % screensize = get(0,'screensize');
% % % % P0 = screensize(4)*[0.7 1]*.8;
% % % % F = figure('Units','Pixels','Position',[(screensize(3:4)-P0)/2 P0]);
% % % % AxP = P0./[1 3];
% % % % 
% % % % Ax6 = axes('Units','Pixels','Position',[1 1 P0(1)/2 P0(2)/3],'tag','Hod','ygrid','on','xgrid','on');
% % % % Ax5 = axes('Units','Pixels','Position',[P0(1)/2  1 P0(1)/2 P0(2)/3],'tag','RadPat','ygrid','on','xgrid','on','nextplot','add');
% % % % title(Ax6,'Годограмма')
% % % % title(Ax5,'Диаграмма направленности')
% % % % ylabel(Ax6,'Y')
% % % % xlabel(Ax6,'X')
% % % % ylabel(Ax5,'Y')
% % % % xlabel(Ax5,'X')
% % % % 
% % % % op = get(Ax6,'TightInset') + get(Ax6,'Position');
% % % % % H = max([op(3)-1.5*op(1) op(4)-1.5*op(2)])-60;
% % % % H = P0(1)/2 - 1.5*op(1);
% % % % H2 = P0(1)/2 - 1.5*op(1) - 40;
% % % % set(Ax6,'Position',[op(1:2) H H])
% % % % set(Ax5,'Position',[P0(1)-H-.5*op(1) op(2) H H])
% % % % 
% % % % Ax1 = axes('Units','Pixels','Position',[op(1) op(4)+op(2) P0(1)-1.5*op(1) H2],'tag','P','ygrid','on');
% % % % xlabel(Ax1,'Номер приемника')
% % % % ylabel(Ax1,'Время')
% % % % title(Ax1,'Радиальная компонента')
% % % % 
% % % % op2 = get(Ax1,'TightInset') + get(Ax1,'Position');
% % % % Ax2 = axes('Units','Pixels','Position',[op(1) op2(4)+op2(2) P0(1)-1.5*op(1) H2],'tag','P','ygrid','on');
% % % % title(Ax2,'Трансверсальная компонента')
% % % % ylabel(Ax2,'Время')
% % % % xlabel(Ax2,'Номер приемника')

GeneralPath  = 'data';
FilePath = struct2cell(dir(fullfile(GeneralPath,'*.mat')))';


tmpFilesList = cellfun(@(x) strsplit(x,'___'),FilePath(:,1),'uni',false);
tmpFilesList = reshape([tmpFilesList{:}],3,[])';
indx = ismember(tmpFilesList(:,3),'Radius_200.mat');
tmpFilesList = tmpFilesList(indx,:);
FilePath = FilePath(indx,:);

NumberFiles = length(FilePath);

% limRad = zeros(NumberFiles,1);
% limHod = zeros(NumberFiles,1);
% limTime = zeros(NumberFiles,1);
% for jk = 1:length(FilePath)
%     tmpFileName = fullfile(GeneralPath,FilePath{jk,1});
%     tmpM = load(tmpFileName);
%     tmprad1 = [tmpM.Model.RadiationPatternVp(:); tmpM.Model.RadiationPatternVs(:)];
%     tmprad1(isnan(tmprad1)) = [];
%     if ~isempty(tmprad1)
%         limRad(jk) = max(abs(tmprad1(:)));
%     end
%     
%     tmphod1 = [tmpM.Model.HodogramVp(:); tmpM.Model.HodogramVs(:)];
%     tmphod1(isnan(tmphod1)) = [];
%     if ~isempty(tmphod1)
%         limHod(jk) = max(abs(tmphod1(:)));
%     end
%     
%     limTime1 = round(([tmpM.Model.TimeVp(:); tmpM.Model.TimeVs(:)]-tmpM.Model.T0)/tmpM.Model.dt);
%     limTime1(isnan(limTime1)) = [];
%     if ~isempty(tmphod1)
%         limTime(jk) = max(abs(limTime1(:)));
%     end
%     
% end
% limHod = max(limHod(:));
% limRad = max(limRad(:));
% limTime = max(limTime(:));

limTime = 2775;
limRad = 0.9263;
limHod = 1.0074;
PlotFunc = @(x,s,r,jrec) x + repmat(sort(repmat(jrec,1,1)),s,1);
jrec = 1:5:180;
A = 20;
K = 1;

SaveFold = 'data';
Tight = 1;
% jtime = 1:limTime+500;
screensize = get(0,'screensize');
for jk = 1:length(FilePath)
close all
Fig = figure('color',[1 1 1],'position',[[680   558]/2   [560   420]*2]);
PP = get(Fig,'Position');
PP = PP(3:4);
% PP = 2.5*PP;
% set(Fig,'Position',[(screensize(3:4) - PP)/2 PP])
tmpFileName = fullfile(GeneralPath,FilePath{jk,1});
tmpM = load(tmpFileName);
Model = tmpM.Model;

if ~isfield(Model,'Inversion')
    continue
end

%%%%%%%%%%

datmax = max(abs([Model.HodogramVp(:); Model.HodogramVs(:);]));

if isnan(datmax)
    continue;
end
jk
datmax = limHod;

v1p = Model.v1;
v1s = .7*Model.v1;
urp = 1*Model.HodogramVp(:,1:size(Model.UX,2))/datmax;
utp = 1*Model.HodogramVp(:,size(Model.UX,2)+(1:size(Model.UX,2)))/datmax;

urs = 1*Model.HodogramVs(:,1:size(Model.UX,2))/datmax;
uts = 1*Model.HodogramVs(:,size(Model.UX,2)+(1:size(Model.UX,2)))/datmax;

A1 = subplot(121);
for k = 1:size(Model.UX,2)
    ux = urp(:,k)*Model.v1(k,1) + utp(:,k)*Model.v2(k,1);
    uy = urp(:,k)*Model.v1(k,2) + utp(:,k)*Model.v2(k,2);
    plot(v1p(k,1) + ux,v1p(k,2) + uy,'color',[0 0 .8]);hold on;
    
    ux = urs(:,k)*Model.v1(k,1) + uts(:,k)*Model.v2(k,1);
    uy = urs(:,k)*Model.v1(k,2) + uts(:,k)*Model.v2(k,2);
    plot(v1s(k,1) + ux,v1s(k,2) + uy,'color',[.8 0 0])
end
axis('tight','equal','square')
lim = max(abs([get(gca,'xlim') get(gca,'ylim')]));
if Tight == 1
    kl = lim;
else
    kl = limHod*1.4;
end
set(gca,'xlim',kl*[-1 1]*1,'ylim',kl*[-1 1]*1,'xticklabel',[],'yticklabel',[])
title('Годограмма')
ylabel('Y')
xlabel('X')

subplot(122);
Radp = Model.RadiationPatternVp;
Rads = Model.RadiationPatternVs;

plot(Radp(:,1),Radp(:,2),'linewidth',2,'color',[0 0 .8]);hold on;
plot(Rads(:,1),Rads(:,2),'linewidth',2,'color',[.8 0 0]);hold on;


[up,us] = F_ISO_AMG(Model.Inversion);

D = [up;us];
D = Model.Inversion.K*D./max(abs(D(:)));
Ap = sqrt(sum(D(1:length(Model.v1),:).^2,2));
As = sqrt(sum(D(length(Model.v1)+(1:length(Model.v1)),:).^2,2));
RFp = [Ap.*Model.v1(:,1) Ap.*Model.v1(:,2)]/3; % radiation func p
RFs = [As.*Model.v1(:,1) As.*Model.v1(:,2)]/3; % radiation func s

c1 = plot(RFp(:,1),RFp(:,2),'.b','tag','inv');hold on;
c2 = plot(RFs(:,1),RFs(:,2),'.r','tag','inv');hold on;
text(0,.8*kl,sprintf('Vp = %.f; \n Vs = %.f',Model.Inversion.Velocity(1),Model.Inversion.Velocity(2)))
% text(0, -.9*kl,sprintf('[%.3f, %.3f, \n %.3f, %.3f]',Model.Inversion.M0(1,1),Model.Inversion.M0(1,2),Model.Inversion.M0(2,1),Model.Inversion.M0(2,2))')
axis('tight','equal')
lim = max(abs([get(gca,'xlim') get(gca,'ylim')]));
if Tight == 1
    kl = lim;
else
    kl = limRad;
end

set(gca,'xlim',kl*[-1 1]*1.,'ylim',kl*[-1 1]*1)
plot([0 0],[kl 0],'color',[0 0 0],'linewidth',1,'linestyle',':');hold on;

title('Диаграмма направленности')
ylabel('Y')
xlabel('X')

set(A1,'Units','Pixels');
P0 = get(A1,'Position');


uicontrol('parent',Fig,'style','text','Position',[P0(1) 650 PP(2) 20],...
    'string',sprintf('Тип трещины: %s;   Нагружение: %s;',...
    Model.Crack,Model.Calculation),...
    'backgroundcolor',[1 1 1],...
    'foregroundcolor',[0 0 0]);

drawnow
folder = fullfile(SaveFold,[Model.Crack '_' Model.Calculation]);
if ~exist(folder,'dir')
    mkdir(folder);
end
filename = ['R_' FilePath{jk,1}(12:end-4) '.png'];
C = getframe(Fig);
imwrite(C.cdata,fullfile(folder,filename));
% print(Fig, '-dpng','-r300', fullfile(folder,filename))
end