clear variables;close all;

GeneralPath  = 'data';
FilePath = struct2cell(dir(fullfile(GeneralPath, '*.mat')))';

data = [];
for k = 1:length(FilePath)
    try
    filename = FilePath{k,1};
    model = load(fullfile(GeneralPath, filename));
    t0 = model.Model.T0;
    dt = model.Model.dt;
    v1 = model.Model.v1;
    v2 = model.Model.v2;
    recs = model.Model.Receiver;
    crp = model.Model.HodogramVp(:, 1:180);
    ctp = model.Model.HodogramVp(:, 181:360);
    crs = model.Model.HodogramVs(:, 1:180);
    cts = model.Model.HodogramVs(:, 181:360);
    rpp = model.Model.RadiationPatternVp;
    rps = model.Model.RadiationPatternVs;
    
    radius = filename;
    
    cur_data = struct('filename', filename,'t0',t0,...
        'dt', dt, 'v1', v1,'v2',v2,'recs',recs, 'crp',crp, 'ctp', ctp,'crs',crs,'cts',cts,'rpp',rpp,'rps',rps);
    
    data = cat(1,data, cur_data);
    catch
        continue
    end
    
    
end
save('data','data')