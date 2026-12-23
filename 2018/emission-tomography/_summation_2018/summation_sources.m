%generate_sources
clear variables;
close all
design_path = 'data';
velocity_model_path = 'data';
weight_model_path = 'data';
data_path = 'data';

weight_model = load(weight_model_path);
velocity_model = load(velocity_model_path);
design = load(design_path);

files = dir(fullfile(data_path,'*.mat'));
files = struct2cell(files);
files0 = files;
files = fullfile(data_path, files(1,:));

weight_model = weight_model.weigth_model;
xyz = velocity_model.xys;
xyz(:,3) = velocity_model.ZS;
nn = size(xyz,1);
nx = 70;
ny = 48;
nr = 360;
tr_times = zeros(nr,nn);
dt = 0.0020;
np = 180;
P = linspace(0,2*pi, np);
for j = 1:nn
    times = velocity_model.travel_times(:,j);
    times = times - min(times(:));
    times = round(times/dt)+ 1;
    tr_times(:,j) = times;
end

rec = cat(2, design.rec, zeros(length(design.rec), 1));
wind = 70;
for k = 1:length(files);
    
    
    filter_bp = [0 15 50 100];
    data = load(fullfile(files{k}));
    Data = data.data.Data;
    ns = size(Data,1);
    nr = size(Data,2);
    
%     if k + 1 <= length(files)
%         data2 = load(files{k+1});
%         Data2 = data2.data.Data;
%         Data = cat(1,Data,Data2);
%     end
    
    solu_value = zeros(ns, size(tr_times,2));
    solu_jmoment = zeros(ns, size(tr_times,2));
%     solu_moment_type = cell(ns, 7, size(tr_times,2));
    Data = detrend(Data,'constant');
    Data = FiltSignal(Data,dt,filter_bp);
    
    
    for j_sou = 1: size(xyz, 1)
        fprintf('>>> file %.f, source %.2f  \n', k,100*j_sou/size(xyz, 1))
        sou = xyz(j_sou, :);
        
        weight = weight_model(j_sou).weight;
        
        np = size(weight, 2);
        cur_times = repmat(tr_times(:, j_sou), 1, np);
        stack = summation(Data, cur_times, weight);
        weight_norm = sum(abs(weight));
        stack = stack./repmat(weight_norm(:)', size(stack,1), 1);
        stack = moving_average(abs(stack), wind);
        stack = stack(1:ns, :);
        [cur_val, jm] = max(stack, [], 2);
        
        solu_value(:, j_sou) = cur_val;
        solu_jmoment(:, j_sou) = int16(jm);

    end
    save(fullfile('data',...
        ['solu_' files0{1,k}]),'solu_value', 'solu_jmoment')
end