clear all; close all;
GeneralPath  = 'data';
FilePath = struct2cell(dir(fullfile(GeneralPath,'*.mat')))';

jrec = 1:5:180;
A = 20;
K = 1;

Report = [];
ind = 1;
for jk = 1:length(FilePath)
    
    tmpFileName = fullfile(GeneralPath,FilePath{jk,1});
    tmpM = load(tmpFileName);
    Model = tmpM.Model;
    

    
    datmax = max(abs([Model.HodogramVp(:); Model.HodogramVs(:);]));
    
    if isnan(datmax)
        delete(fullfile(GeneralPath,FilePath{jk,1}));
        continue;
    end
    
    FileParts = strsplit(FilePath{jk,1},'_');
    Report(ind).FractureLength =  FileParts{1}(2:end);
    Report(ind).ActsNumber =  FileParts{2}(2:end);
    Report(ind).SpeedOpening =  FileParts{3}(2:end);
    Report(ind).RockType =  FileParts{4}(2:end);
    Report(ind).CrackOpeningType =  FileParts{5}(2:end);
    Report(ind).MediaType =  FileParts{6}(2:end);
    
    UR2 = Model.UR(:,jrec);
    UT2 = Model.UT(:,jrec);
    [WP,WS] = Cdetrend(UR2,UT2);
    Ns = size(UR2,1);
    Nr = size(UR2,2);
    Time = (Model.Time(1:Ns))';
    tvp = (Model.TimeVp)';
    tvs = (Model.TimeVs)';
    
    Report(ind).Time = Time;
    Report(ind).tvs = tvs;
    Report(ind).tvp = tvp;
    Report(ind).WP = WP;
    Report(ind).WS = WS;
    Report(ind).HMax = datmax;
    Report(ind).WMax = max(abs([WP(:);WS(:)]));
    
    v1p = Model.v1;
    v1s = .8*Model.v1;
    
    urp = Model.HodogramVp(:,1:size(Model.UX,2))/datmax;
    utp = Model.HodogramVp(:,size(Model.UX,2)+(1:size(Model.UX,2)))/datmax;
    
    urs = Model.HodogramVs(:,1:size(Model.UX,2))/datmax;
    uts = Model.HodogramVs(:,size(Model.UX,2)+(1:size(Model.UX,2)))/datmax;
    
    HPx = zeros(size(urp,1),size(Model.UX,2));
    HPy = zeros(size(urp,1),size(Model.UX,2));
    HSx = zeros(size(urs,1),size(Model.UX,2));
    HSy = zeros(size(urs,1),size(Model.UX,2));
    for k = 1:size(Model.UX,2)
        ux = urp(:,k)*Model.v1(k,1) + utp(:,k)*Model.v2(k,1);
        uy = urp(:,k)*Model.v1(k,2) + utp(:,k)*Model.v2(k,2);
        
        HPx(:,k) = v1p(k,1) + ux;
        HPy(:,k) = v1p(k,2) + uy;
        %     plot(v1p(k,1) + ux,v1p(k,2) + uy,'color',[0 0 .8]);hold on;
        
        
        ux = urs(:,k)*Model.v1(k,1) + uts(:,k)*Model.v2(k,1);
        uy = urs(:,k)*Model.v1(k,2) + uts(:,k)*Model.v2(k,2);
        
        HSx(:,k) = v1s(k,1) + ux;
        HSy(:,k) = v1s(k,2) + uy;
        %     plot(v1s(k,1) + ux,v1s(k,2) + uy,'color',[.8 0 0])
    end
    
    Report(ind).HPx = HPx;
    Report(ind).HPy = HPy;
    Report(ind).HSx = HSx;
    Report(ind).HSy = HSy;
    
    Report(ind).RPo = Model.RadiationPatternVp;
    Report(ind).RSo = Model.RadiationPatternVs;
    
    [up,us] = F_ISO_AMG(Model.Inversion);
    
    D = [up;us];
    D = Model.Inversion.K*D./max(abs(D(:)));
    Ap = sqrt(sum(D(1:length(Model.v1),:).^2,2));
    As = sqrt(sum(D(length(Model.v1)+(1:length(Model.v1)),:).^2,2));
    Report(ind).RPi = [Ap.*Model.v1(:,1) Ap.*Model.v1(:,2)]; % radiation func p
    Report(ind).RSi = [As.*Model.v1(:,1) As.*Model.v1(:,2)]; % radiation func s
    
    
    Report(ind).RMax = max(abs([Report(ind).RPo(:);Report(ind).RSo(:);Report(ind).RPi(:);Report(ind).RSi(:)]));
    ind = ind + 1
end
TableReport = struct2table(Report);
save('ProcReport_150517','TableReport')