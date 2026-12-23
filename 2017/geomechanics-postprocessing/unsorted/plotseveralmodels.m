clear variables;
close all;

load('ProcReport_150517.mat')

Fields = {...
    'FractureLength','00';...
    'ActsNumber',[];...
    'SpeedOpening','30';...
    'RockType','1';...
    'MediaType','1e';...
    'CrackOpeningType','P'};

% Fields = {...
%     'FractureLength',[];...
%     'ActsNumber','20';...
%     'SpeedOpening','30';...
%     'RockType','1';...
%     'MediaType','1e';...
%     'CrackOpeningType','P'};
% Fields = {...
%     'FractureLength','00';...
%     'ActsNumber','20';...
%     'SpeedOpening',[];...
%     'RockType',[];...
%     'MediaType','1e';...
%     'CrackOpeningType','P'};

% Fields = {...
%     'FractureLength','00';...
%     'ActsNumber','10';...
%     'SpeedOpening','30';...
%     'RockType','1';...
%     'MediaType',[];...
%     'CrackOpeningType','P'};

Report2 = TableReport;
for k = 1:size(Fields,1)
    if isempty(Fields{k,2})
        continue;
    end
%     string = [string sprintf([Fields{k,1} '_%s___'],Fields{k,2})];
    Report2 = Report2(ismember(table2cell(Report2(:,Fields{k,1})),Fields{k,2}),:);
end


switch size(Report2,1)
    case 0
        return;
    case 1
        L = 1; C = 1;
    case 2
        L = 1; C = 2;
    case 3
        L = 1; C = 3;
    case 4
        L = 2; C = 2;
    otherwise
        C = 3;
        L = ceil(size(Report2,1)/3);
end

FullMaxH = max(Report2{:,'HMax'});
FullMaxW = max(Report2{:,'WMax'});
FullMaxR = .95*max(Report2{:,'RMax'});

Fig = figure('units','pixels');
scr = get(0,'screensize');
P0 = get(Fig,'position')*2;
set(Fig,'position',[(scr(3:4)-P0(3:4))/2 P0(3:4)])
% lim = .08;
lim = FullMaxR;
interv = 84:97;
for k = 1:size(Report2,1)

    subplot(L,C,k)
    RP = Report2{k,'RPo'}{:};
    RP(interv,:) = nan;
    
    RS = Report2{k,'RSo'}{:};
    RS(interv,:) = nan;
    
%     if strfind(Report2{k,'MediaType'}{:},'pl')
%         RP = RP/3;
%         RS = RS/3;
%     end
    plot(RP(:,1),RP(:,2),...
        'linewidth',2,'color','b','tag',['rad_' 'P']);hold on;
    
    
    plot(RS(:,1),RS(:,2),...
        'linewidth',2,'color','r','tag',['rad_' 'S']);
    set(gca,'xlim',lim*[-1 1],'ylim',lim*[-1 1])
    title(sprintf('FL: %s, AN: %s, OS: %s, RT: %s, OT: %s, MT: %s,',...
        Report2{k,'FractureLength'}{:}, Report2{k,'ActsNumber'}{:},...
Report2{k,'SpeedOpening'}{:}, Report2{k,'RockType'}{:},Report2{k,'CrackOpeningType'}{:},...
Report2{k,'MediaType'}{:}),'interpreter','none',...
            'fontsize',8,'fontweight','normal');
        axis('square');
        text(-lim*.9,.9*lim,[char(1039+k) ')'],'HorizontalAlignment','left','VerticalAlignment','top')
    grid on;
end
datestr(now,'ddmmyyyyHHMM')
filename = [datestr(now,'ddmmyyyyHHMMSS') '.png'];
print(Fig, '-dpng','-r300', fullfile('data',filename))

% figure
% NM = size(Report2,1);
% for k = 1:NM%
%     tmp = load(fullfile(GeneralPath,Filename{k}));
%     CurModel = tmp.Model;
%     
%     SpR = abs(fftshift(fft(CurModel.UR)));
%     SpT = abs(fftshift(fft(CurModel.UT)));
%     Nr = size(SpT,1)/2+1;
%     
%     SpR = SpR(Nr:end,:);
%     SpR = sum(SpR,2);
%     
% %     subplot(NM,1,k)
% subplot(L,C,k)
%     om = linspace(0,1/2/CurModel.dt,size(SpR,1));
%     plot(om,SpR,'b');
%     %     
% %     plot(CurModel.RadiationPatternVp(:,1),CurModel.RadiationPatternVp(:,2),...
% %         'linewidth',2,'color','b','tag',['rad_' 'P']);hold on;
% %     plot(CurModel.RadiationPatternVs(:,1),CurModel.RadiationPatternVs(:,2),...
% %         'linewidth',2,'color','r','tag',['rad_' 'S']);
% %     set(gca,'xlim',lim*[-1 1],'ylim',lim*[-1 1])
%     title(sprintf('%s; %s',...
%             CurModel.Crack,CurModel.Calculation),'interpreter','none',...
%             'fontsize',8,'fontweight','normal');
%         axis('tight');
%         set(gca,'xlim',[0 50])
%         grid on;
% end
% filename = [string '.png'];
% print(Fig, '-dpng','-r300', fullfile('data',filename))
