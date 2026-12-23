%%%%%%%%%
clear variables;close all;

GeneralPath  = 'data';
FilePath = struct2cell(dir(fullfile(GeneralPath,'*.mat')))';


tmpFilesList = cellfun(@(x) strsplit(x,'___'),FilePath(:,1),'uni',false);
tmpFilesList = reshape([tmpFilesList{:}],3,[])';
indx = ismember(tmpFilesList(:,3),'Radius_200.mat');
tmpFilesList = tmpFilesList(indx,:);
FilePath = FilePath(indx,:);

NumberFiles = length(FilePath);

CurrentFileNumber = 1;
while CurrentFileNumber <= NumberFiles
    
    CurrentFileName = fullfile(GeneralPath,FilePath{CurrentFileNumber,1});
    tmpName = tmpFilesList{CurrentFileNumber,1};
    tmp = load(CurrentFileName);
    CurModel = tmp.Model;
    Report(CurrentFileNumber).Filename = FilePath{CurrentFileNumber,1};
    Report(CurrentFileNumber).Release = tmpName(1:10);
    Report(CurrentFileNumber).CrackType = tmpName(12:end);
    
    tmpName = strsplit(tmpFilesList{CurrentFileNumber,2},'_');
    Report(CurrentFileNumber).PressureType = tmpName{2};
    Report(CurrentFileNumber).RockType = tmpName{1};
    Report(CurrentFileNumber).RockName = CurModel.Media.Name;
    Report(CurrentFileNumber).MediaType = tmpName{3};
    Report(CurrentFileNumber).Radius = CurModel.Radius;
    Report(CurrentFileNumber).Time0 = CurModel.Time(1);
    Report(CurrentFileNumber).TimeVp1 = CurModel.TimeVp(1);
    Report(CurrentFileNumber).TimeVp2 = CurModel.TimeVp(2);
    Report(CurrentFileNumber).TimeVp3 = CurModel.TimeVp(3);
    Report(CurrentFileNumber).TimeVs1 = CurModel.TimeVs(1);
    Report(CurrentFileNumber).TimeVs2 = CurModel.TimeVs(2);
    Report(CurrentFileNumber).TimeVs3 = CurModel.TimeVs(3);
    tmpP = CurModel.AmplitudeVp;
    tmpP(isnan(tmpP)) = [];
    if isempty(tmpP)
        tmpP = 0;
    end
    tmpS = CurModel.AmplitudeVs;
    tmpS(isnan(tmpS)) = [];
    if isempty(tmpS)
        tmpS = 0;
    end
    Report(CurrentFileNumber).MaxAmplitude = max(abs([tmpS(:); tmpP(:)]));
    Report(CurrentFileNumber).MaxAmplitudeVp = max(abs(tmpP(:)));
    Report(CurrentFileNumber).MaxAmplitudeVs = max(abs(tmpS(:)));
    Report(CurrentFileNumber).Vp0 = CurModel.Media.Vp0;
    Report(CurrentFileNumber).Vs0 = CurModel.Media.Vs0;
    Report(CurrentFileNumber).Vp0_Vs0 = CurModel.Media.Vp0/CurModel.Media.Vs0;
    Report(CurrentFileNumber).tVs_tVp = CurModel.TimeVs(2)/CurModel.TimeVp(2);
    Report(CurrentFileNumber).VpI_VsI = nan;
    Report(CurrentFileNumber).M11 = nan;
    Report(CurrentFileNumber).M12 = nan;
    Report(CurrentFileNumber).M22 = nan;
    Report(CurrentFileNumber).Miso = nan;
    Report(CurrentFileNumber).Mdc = nan;
    Report(CurrentFileNumber).eigMax = nan;
    Report(CurrentFileNumber).eigMin = nan;
    Report(CurrentFileNumber).Angle = nan;
    Report(CurrentFileNumber).eigVector = [nan nan];
    if isfield(CurModel,'Inversion')
        Report(CurrentFileNumber).VpI = CurModel.Inversion.Velocity(1);
        Report(CurrentFileNumber).VsI = CurModel.Inversion.Velocity(2);
        Report(CurrentFileNumber).VpI_VsI = CurModel.Inversion.Velocity(1)/CurModel.Inversion.Velocity(2);
        Report(CurrentFileNumber).M11 = CurModel.Inversion.M11;
        Report(CurrentFileNumber).M12 = CurModel.Inversion.M12;
        Report(CurrentFileNumber).M22 = CurModel.Inversion.M22;
        Report(CurrentFileNumber).Miso = CurModel.Inversion.Miso;
        Report(CurrentFileNumber).Mdc = CurModel.Inversion.Mdc;
        Report(CurrentFileNumber).eigMax = CurModel.Inversion.eigMax;
        Report(CurrentFileNumber).eigMin = CurModel.Inversion.eigMin;
        Report(CurrentFileNumber).Angle = CurModel.Inversion.Angle;
        Report(CurrentFileNumber).eigVector = CurModel.Inversion.eigVector;
    end
%     filename = [FilePath{CurrentFileNumber,1}(1:end-4) '.png'];
%     C = getframe(Fig);
%     imwrite(C.cdata,fullfile('data',filename));
    %             print(Fig, '-dpng','-r300', fullfile('data',filename))
    
    CurrentFileNumber = CurrentFileNumber + 1;
    CurrentFileNumber
end