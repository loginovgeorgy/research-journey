%generate_sources
clear variables;
close all

design_path = 'data';
weight_model_path = 'data';


design = load(design_path);
load('sources_tmp.mat')
xyz = sources;
nn = size(xyz,1);
nx = 70;
ny = 48;
nr = 360;

np = 180;
azimuth = linspace(0,2*pi, np);

rec = cat(2, design.rec, zeros(length(design.rec), 1));
weigth_model = struct();
moment_model = struct();
for j_sou = 1: size(xyz, 1)
    fprintf('>>> source %.2f  \n', 100*j_sou/size(xyz, 1))
    sou = xyz(j_sou, :);
    
    
    moment_dc = zeros(np, 6);
    moment_clvd = zeros(np, 6);
    weight_dc = zeros(np, nr);
    weight_clvd = zeros(np, nr);
    
    for jm = 1:length(azimuth)
        jazimuth = azimuth(jm);
        mdc = [0 1 0;1 0 0;0 0 0];
        mclvd = [-1 0 0;-1 0 0;0 0 2];
        Aa = [...
            cos(jazimuth) -sin(jazimuth) 0 ;...
            sin(jazimuth) cos(jazimuth) 0 ;...
            0 0 1];
        mdc = Aa*mdc*Aa';
        mclvd = Aa*mclvd*Aa';
        
        moment_dc(jm,:) = moment_convert(mdc);
        moment_clvd(jm,:) = moment_convert(mclvd);
        
        amp = vvp_amplitudes(sou, rec, mdc);
        weight_dc(jm, :) = get_weight(amp, 'dc');
        
        amp = vvp_amplitudes(sou, rec, mclvd);
        weight_clvd(jm, :) = get_weight(amp, 'dc');
    end
    
    weight = cat(1, weight_dc, weight_clvd);
    [weight, ia, ic] = unique(weight, 'rows');
    weight = cat(1, ones(1, 360), weight);
    weight = weight';
    moment_dc = num2cell(moment_dc);
    moment_dc(:, end + 1) = {'dc'};
    moment_clvd = num2cell(moment_clvd);
    moment_clvd(:, end + 1) = {'clvd'};
    
    moment = cat(1, moment_dc, moment_clvd);
    moment = moment(ia, :);
    moment = cat(1, [num2cell([1 1 1 0 0 0]), {'iso'}],  moment);
    moment_model(j_sou).moment = moment;
    weigth_model(j_sou).weight = weight;
end
%%
% moment_type = {}
save(fullfile(weight_model_path, ['weight_model_azimuth_n' num2str(np)]), 'weigth_model')
save(fullfile(weight_model_path, ['moment_model_azimuth_n' num2str(np)]), 'moment_model')