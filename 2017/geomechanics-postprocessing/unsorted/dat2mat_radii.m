clear variables;
% SavePath = 'data';
% path = 'data';
% folder = {'HWork_2018_03Wave_03Wave_2Tip1803P2';'HWork_2018_03Wave_03Wave_2Tip1803P4';'HWork_2018_03Wave_03Wave_2Tip1803P5';'HWork_2018_03Wave_03Wave_2Tip1803P6' };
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

% SavePath = 'data';
% path = 'data';
% folder = {'HWork_2018_03Hyd_1803_1'};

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
% folder = {'data'};
% models = {{'1_P_10_05';'1_P_10_10';'1_P_30_03';'1_P_30_05';'1_P_30_10';'1_P_30_15';'1_P_50_03';'1_P_50_10';'2_P_10_10';'2_P_30_05';'2_P_30_10'}};
% CrackModel = {'W_Cr0217_1_V3_(Wave_20)_1';'W_Cr0217_1_V3_(Wave_20_3)_1'};
% CrackModel = {'W_Cr0117_1 (Wave_10)_2';'W_Cr0117_1 (Wave_10_3)';'W_Cr0117_1 (Wave_10_3)_1';'W_Cr0117_1 (Wave_10_3_2)';'W_Cr0117_1 (Wave_10_3_3)';'W_Cr0117_1 (Wave_20)';'W_Cr0117_1 (Wave_20_3)';'W_Cr0117_1 (Wave_20_3)_1';'W_Cr0117_1 (Wave_20_3_2)';'W_Cr0117_1+V1 (Wave_10)';'W_Cr0117_1+V1 (Wave_2)';'W_Cr0117_1+V1 (Wave_20)';'W_Cr0117_1+V1 (Wave_20_3)';'W_Cr0117_1+V1 (Wave_5)';'W_Cr0117_1+VV (Wave_10)';'W_Cr0117_1+VV (Wave_10)_1';'W_Cr0117_1+VV (Wave_20)';'W_Cr0117_1+VV (Wave_20_3)';'W_Cr0117_1+VV (Wave_5)';'W_Cr0217_1 (Wave_20)_1';'W_Cr0217_1 (Wave_20_3)_1';'W_Cr0217_1 (Wave_5)_1'};
% CrackModel = {'W_Cr0117_1 (Wave_20)';'W_Cr0217_1+VV_(Wave_20)_1';'W_Cr0217_1_(Wave_20)_2';'W_Cr0217_1_(Wave_20_3)_2';'W_Cr0217_1_(Wave_5)_2';'W_Cr0217_1_V3_(Wave_20)_1'};
% PressureModel = {'1_PS_1';'1_P_1';'1_P_1e';'1_P_1pl';'1_P_2pl';'2_PS_1';'2_P_1';'2_P_1e';'2_P_1pl';'2_P_2pl';'3_PS_1';'3_P_1';'3_P_1e';'3_P_1pl';'3_P_2pl'};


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
% Vp0 = 3.7644e+03;
% Vs0 = 2.3500e+03;
jj = 1501;
kk = 1501;

j_fr = jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;
Media.Media1 = struct('Name',Name,'K_a',K_a,'M_U',M_U,'Rho',Rho,'Vp0',Vp0,'Vs0',Vs0,'Source',[j_fr k_fr0],'j_fr',j_fr,'k_fr0',k_fr0,'k_frkk',k_frkk);

% %%%%% Media 2
% Name = 'Карбонатно-глинисто-кремнистая с переменным содержанием компонентов';
% K_a = 0.04540; % модуль сжатия (Мбар=10^11 Па)
% M_U = 0.030404; % модуль сдвига (Мбар=10^11 Па)
% 
% Rho = 2.4; % плотность (г/см^3);
% Rho = Rho*.001/(.01^3); %transfer to kg/m^3 2.4000e+03
% K_a = K_a*1e11; %transfer to H/m^2 4.5400e+09
% M_U = M_U*1e11; %transfer to H/m^2 3.0404e+09
% Vp0 = sqrt((K_a+4*M_U/3)/Rho); % m/s 1.8923e
% Vs0 = sqrt((M_U)/Rho); % m/s 1.1255e
% 
% jj = 1501;
% kk = 1501;
% 
% j_fr = jj/2+1;
% k_fr0 = (kk*2)/5;
% k_frkk = (kk*3)/5;
% Media.Media2 = struct('Name',Name,'K_a',K_a,'M_U',M_U,'Rho',Rho,'Vp0',Vp0,'Vs0',Vs0,'Source',[j_fr k_fr0],'j_fr',j_fr,'k_fr0',k_fr0,'k_frkk',k_frkk);
% 
% %%%%% Media 3
% K_a = 0.035290; % модуль сжатия (Мбар=10^11 Па)
% M_U = 0.01820; % модуль сдвига (Мбар=10^11 Па)
% 
% Name = 'Керогеново-глинисто-кремнистая';
% Rho = 2.4; % плотность (г/см^3);
% Rho = Rho*.001/(.01^3); %transfer to kg/m^3 2.4000e+03
% K_a = K_a*1e11; %transfer to H/m^2 3.5290e+09
% M_U = M_U*1e11; %transfer to H/m^2 1.8200e+09
% Vp0 = sqrt((K_a+4*M_U/3)/Rho); % m/s  1.5753e+03
% Vs0 = sqrt((M_U)/Rho); % m/s 870.8234
% 
% jj = 1501;
% kk = 1501;
% 
% j_fr = jj/2+1;
% k_fr0 = (kk*2)/5;
% k_frkk = (kk*3)/5;
% Media.Media3 = struct('Name',Name,'K_a',K_a,'M_U',M_U,'Rho',Rho,'Vp0',Vp0,'Vs0',Vs0,'Source',[j_fr k_fr0],'j_fr',j_fr,'k_fr0',k_fr0,'k_frkk',k_frkk);
% 
% проверь 12й

jRadius = [25 50 100 150 200];
R = 0:5;
R = [1,2,3,10,20,30];
for k = 1:size(folder,1)
    
    fol_path = folder{k,1};
    [~,crack_model] = fileparts(fol_path);

    
    for j = 1:length(models{k})
        model_path = models{k}{j};
        
        for l = 1:length(R)
            fprintf('Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                k,size(folder,1),j,length(models{k}),l,5)
            
            uxpath = fullfile(fol_path,model_path,['UX_' num2str(R(l)) '.dat']);
            uypath = fullfile(fol_path,model_path,['UY_' num2str(R(l)) '.dat']);
            ux = (exist(uxpath,'file') ~=0);
            uy = (exist(uypath,'file') ~=0);
            
            if ~ux || ~uy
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
            
            if exist(fullfile(fol_path,model_path,['XY_' num2str(R(l)) '.dat']),'file')
                Receiver = importdata(fullfile(fol_path,model_path,['XY_' num2str(R(l)) '.dat']));
                if isempty(Receiver)
                    Receiver = load(['Receiver_' num2str(R(l)) '.mat']);
                    Receiver = Receiver.Receiver;
                end
                save(['Receiver_' num2str(R(l))],'Receiver')
            else
                Receiver = load(['Receiver_' num2str(R(l)) '.mat']);
                Receiver = Receiver.Receiver;
            end
            
            nn = min([size(XX,1), size(YY,1)]);
            Time = Time(1:nn);
            NPres = 1;
            Nr0 = size(XX,2);
            
            outr = (floor(Nr0/2)-1):(ceil(Nr0/2)+1);
            try
            Receiver(outr,:) = [];
            catch
                continue
            end
            XX(:,outr) = [];
            YY(:,outr) = [];
            Radius = round(mean(sqrt((Receiver(:,1) - mean(Receiver(:,1))).^2 + (Receiver(:,2) - mean(Receiver(:,2))).^2)));
            ts0 = (Radius*10/Media.(['Media' num2str(NPres)]).Vs0);
            Nr0 = size(XX,2);
            
            Ns = min([size(XX,1) size(YY,1)]);
%             Ns = find((Time - Time(1)) <= 3*ts0, 1, 'last');
%             Ns = max([Ns 3000]);
            if Ns > length(Time)
                Ns = length(Time); end
            jrec = sort(unique(round(linspace(1,Nr0,180))));
            
            UX = XX(1:Ns,jrec);
            UY = YY(1:Ns,jrec);
            Time = Time(1:Ns);
            
            Ns = size(UX,1);
            Nr = size(UX,2);
            
             
             
%             windowL = reshape((cos(linspace(pi,2*pi,150))+1)/2,[],1);
%             windowR = windowL(end:-1:1);
%             window = [windowL; ones(Ns-2*length(windowL),1); windowR];
%             
%             UX = UX.*repmat(window(:),1,Nr);
%             UY = UY.*repmat(window(:),1,Nr);
%             
%             UX = SignalFilt(UX,'BandPass',[0 1 10 20],Time(2) - Time(1));
%             UY = SignalFilt(UY,'BandPass',[0 1 10 20],Time(2) - Time(1));
%             
%             [UX,UY] = Cdetrend(UX,UY);
            
            Receiver = Receiver(jrec,:);
            
%             XYp1(:,1) = Receiver(:,1) - mean(Receiver(:,1));
%             XYp1(:,2) = Receiver(:,2) - mean(Receiver(:,2));
            XYp1(:,1) = Receiver(:,1) - 750; % mean(Receiver(:,1));
            XYp1(:,2) = Receiver(:,2) - 750; %mean(Receiver(:,2));
            
            v1 = XYp1./repmat(sqrt(sum(XYp1.^2,2)),1,2);
            v2 = ([0 1;-1 0]*v1')';
            
            UR = UX.*repmat(v1(:,1)',Ns,1) + UY.*repmat(v1(:,2)',Ns,1);
            UT = UX.*repmat(v2(:,1)',Ns,1) + UY.*repmat(v2(:,2)',Ns,1);
            
            
            spec = abs(fft(UR(:,1)));
            spec = spec(1: round(length(UR(:,1))/2));
            spec(1:5) = 0;
            [~,fj] = max(spec);
            
            tau0 = (Time(end) - Time(1))/fj;
            
            Model.Crack = crack_model;
            Model.Calculation = model_path;
            Model.Radius = Radius;
            Model.Receiver = Receiver;
            Model.Media = Media.(['Media' num2str(NPres)]);
            
            Model.Time = Time - Time(1);
            Model.dt = Time(2) - Time(1);
            Model.UX = UX;
            Model.UY = UY;
            Model.UR = UR;
            Model.UT = UT;
            
            Model.TimeVp = (Radius*10/Model.Media.Vp0) + [-tau0/2  0 1.5*tau0];
            Model.TimeVs = (Radius*10/Model.Media.Vs0) + [-tau0/2  0 1.5*tau0];
            Model.TimeVp(Model.TimeVp <0) = Model.dt*2;
            Model.TimeVp(Model.TimeVp >  Model.Time(end)) = Model.Time(end-1);
            
            Model.TimeVs(Model.TimeVs <0) = Model.dt*2;
            Model.TimeVs(Model.TimeVs > Model.Time(end)) = Model.Time(end-1);
            Model.v1 = v1;
            Model.v2 = v2;
            
            Model.HodogramVp = nan(Nr,2);
            Model.HodogramVs = nan(Nr,2);
            Model.RadiationPatternVp = nan(Nr,2);
            Model.RadiationPatternVs = nan(Nr,2);
            Model.AmplitudeVp = nan(Nr,1);
            Model.AmplitudeVs = nan(Nr,1);
            Model.T0 = Time(1);
            
            
            
            
            
            
%             for jt = 1 : size(Model.UR,2)
%                 datatmp = interp1([1 size(UR,1)],[UR(1,jt) UR(end,jt)],1:size(UR,1),'linear');
%                 Model.UR(:,jt) = UR(:,jt) - reshape(datatmp,[],1);
%                 
%                 datatmp = interp1([1 size(UT,1)],[UT(1,jt) UT(end,jt)],1:size(UT,1),'linear');
%                 Model.UT(:,jt) = UT(:,jt) - reshape(datatmp,[],1);
%                
%             end
            
            save(fullfile(SavePath,[crack_model '___' model_path '___Radius_' num2str(Radius)]),'Model')
        end
        
        
        
    end
end