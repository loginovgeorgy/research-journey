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

p1 = 25:35;
p2 = 55:65;
p3 = 115:125;
p4 = 145:155;
SaveFold = 'data';
Tight = 1;
% jtime = 1:limTime+500;
screensize = get(0,'screensize');
for jk = 1:length(FilePath)
close all
Fig = figure('color',[1 1 1]);
PP = get(Fig,'Position');
PP = PP(3:4);
% PP = 2.5*PP;
% set(Fig,'Position',[(screensize(3:4) - PP)/2 PP])
tmpFileName = fullfile(GeneralPath,FilePath{jk,1});
tmpM = load(tmpFileName);
Model = tmpM.Model;


UR2 = Model.UR;
UT2 = Model.UT;
% [UR2,UT2] = Cdetrend(UR2,UT2);
Ns = size(UR2,1);
Nr = size(UR2,2);

% Time = Model.Time(1:Ns)';

% normK = max([max(abs(UR2(:))) max(abs(UT2(:)))]);
% if isnan(normK)
%     normK = 1;
% end
% UR2 = UR2./normK;
% UT2 = UT2./normK;
sr = abs((fft(UR2)));
st = abs((fft(UT2)));

Ns2 = round(Ns/2)-1;

sr = sr(1:Ns2,:);
sr(1,:) = 0;

st = st(1:Ns2,:);
st(1,:) = 0;

om = linspace(0,1/2/(Model.dt/10),Ns2);
[Om,Rec] = ndgrid(om,1:size(sr,2));
A1 = subplot(8,2,3:2:15);

plot(om,sum(sr(:,p1),2),'r');hold on;
plot(om,sum(sr(:,p2),2),'g');hold on;
plot(om,sum(sr(:,p3),2),'b');hold on;
plot(om,sum(sr(:,p4),2),'k');hold on;
legend('pi/3','pi/6','-pi/6','-pi/3')
% contourf(Om,Rec,sr)
% set(gca,'xlim',[om(1) om(end)/2],'ylim',[1 size(sr,2)],'xtick',[0 .1 1  10  100  1000 ],...
%     'ytick',[30 60 90 120 150],'yticklabel',{'pi/6','pi/3','pi','2pi/3','5pi/6'},'xscale','log')
% colormap(redwhite(20))
% colorbar

axis tight;
set(gca,'xscale','log','xlim',[om(1) om(end)],'xtick',[0 .1 1  10  100  1000 ])
title('Радиальная компонента')
xlabel('Частота, Гц')

subplot(8,2,4:2:16)
% contourf(Om,Rec,st)
% colormap(redwhite(20))
% colorbar
% set(gca,'xscale','log','xlim',[om(1) om(end)],'ylim',[1 size(sr,2)],'xtick',[0 .1 1  10  100  1000 ],...
%     'ytick',[30 60 90 120 150],'yticklabel',{'pi/6','pi/3','pi','2pi/3','5pi/6'})
plot(om,sum(st(:,p1),2),'r');hold on;
plot(om,sum(st(:,p2),2),'g');hold on;
plot(om,sum(st(:,p3),2),'b');hold on;
plot(om,sum(st(:,p4),2),'k');hold on;
legend('pi/3','pi/6','-pi/6','-pi/3')
axis tight;
set(gca,'xscale','log','xlim',[om(1) om(end)],'xtick',[0 .1 1  10  100  1000 ])

title('Трансверсальная компонента')
xlabel('Частота, Гц')


set(A1,'Units','Pixels');
P0 = get(A1,'Position');
P = P0+get(A1,'TightInset');
        
uicontrol('parent',Fig,'style','text','Position',[P0(1) 380 1000 20],...
    'string',sprintf('Тип трещины: %s;   Нагружение: %s;',...
            Model.Crack,Model.Calculation),...
    'backgroundcolor',[1 1 1],...
    'foregroundcolor',[0 0 0],...
    'HorizontalAlignment','left');

drawnow
folder = fullfile(SaveFold,[Model.Crack '_' Model.Calculation]);
if ~exist(folder,'dir')
    mkdir(folder);
end
filename = ['Sp_' FilePath{jk,1}(1:end-4) '.png'];
C = getframe(Fig);
imwrite(C.cdata,fullfile(folder,filename));
% print(gcf, '-dpng','-r300', fullfile(folder,filename))

%%%%%%%%%%


end