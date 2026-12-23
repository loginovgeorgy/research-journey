clear variables;
% SavePath = 'data';
% path = 'data';
% folder = {'HWork_2018_03Wave_03Wave_2Tip1803P2';'HWork_2018_03Wave_03Wave_2Tip1803P4';'HWork_2018_03Wave_03Wave_2Tip1803P5';'HWork_2018_03Wave_03Wave_2Tip1803P6' };
% SavePath = 'data';
% path = 'data';
% folder = {'HWork_2018_03Wave_03Wave_2Tip1803P1';'HWork_2018_03Wave_03Wave_2Tip1803S1';};

% SavePath = 'data';
% path = 'data';
% folder = {'HWork_2018_04_4Hyd_1804_1'};

SavePath = 'data';
path = 'data';
% folder = {...
%     'GWork_2018_04_3Wave_2Tip1803P2_1';...
%     'GWork_2018_04_3Wave_2Tip1803P2_2';...
%     'GWork_2018_04_3Wave_2Tip1803P2_3';...
%     'GWork_2018_04_3Wave_2Tip1803P2_4';...
%     'HWork_2018_04_4Hyd_1804_1'};
folder = {...
    'Calculated_Models_2018_09_Wave_Layer'};

folder = fullfile(path, folder);
% models = {{'1_S_10_05';'1_S_10_10';'1_S_30_03';'1_S_30_05';'1_S_30_10';'1_S_30_15';'1_S_50_03';'1_S_50_10'}};
models  = {};
for k =1: length(folder)
    temp = struct2cell(dir(folder{k}));
    temp = temp(:,cell2mat(temp(4,:)));
    temp = temp(:, ~strcmp(temp(1,:), '.'));
    temp = temp(:, ~strcmp(temp(1,:), '..'));
    models{k} = temp(1,:);
end
%%

%%%%% Media 1

Name = 'Алевролито-глинистая';
% Rho = 2.4;
% K_a = 0.00305; % модуль сжатия (Мбар=10^11 Па)
% M_U = 0.002480; % модуль сдвига (Мбар=10^11 Па)

Rho = 2.16;
K_a = 0.1510; % модуль сжатия (Мбар=10^11 Па)
M_U = 0.120; % модуль сдвига (Мбар=10^11 Па)

% Rho = 2.4; % плотность (г/см^3);
% K_a = 0.4; % модуль сжатия (Мбар=10^11 Па)
% M_U = 0.2; % модуль сдвига (Мбар=10^11 Па)
   

Rho = Rho*.001/(.01^3); %transfer to kg/m^3
K_a = K_a*1e11; %transfer to H/m^2 3.0500e+09
M_U = M_U*1e11; %transfer to H/m^2 2.4800e+09
Vp0 = sqrt((K_a+4*M_U/3)/Rho); % m/s 1.6275
Vs0 = sqrt((M_U)/Rho); % m/s 1.0165e

R = [0,1,2,3,4,5];
for k = 1:size(folder,1)
    
    fol_path = folder{k,1};
    [~,crack_model] = fileparts(fol_path);

    for j = 1:length(models{k})
        model_path = models{k}{j};
        
        for l = 1:length(R)
            fprintf('Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                k,size(folder,1),j,length(models{k}),l,5)
            
            uxpath = fullfile(fol_path,model_path,['UX_' num2str(R(l)) '.dat']);
            uypath = fullfile(fol_path,model_path,['Uy_' num2str(R(l)) '.dat']);
            repath = fullfile(fol_path,model_path,['XY_' num2str(R(l)) '.dat']);
            ux = (exist(uxpath,'file') ~=0);
            uy = (exist(uypath,'file') ~=0);
            rx = (exist(repath,'file') ~=0);
            if ~ux || ~uy || ~rx
                continue;
            end
            s = dir(uxpath);
            if s.bytes < 1000
                continue
            end
            try
                XX = importdata(uxpath);
                Time = XX(:,1);
                
                XX(:,1) = [];
            catch
                fprintf('Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                k,size(folder,1),j,length(models{k}),l,5)
                continue;
            end
            
            try
                YY = importdata(uypath);
                YY(:,1) = [];
            catch
                fprintf('Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                k,size(folder,1),j,length(models{k}),l,5)
                continue;
            end
            
            try
                Receiver = importdata(repath);
            catch
                continue;
            end
            
            Model = struct('x', XX, 'y', YY, 'Time', Time, 'Receiver', Receiver);

            save(fullfile(SavePath,[crack_model '___' model_path '___Radius_' num2str(R(l))]), 'Model')
        end

    end
end