clear variables;
GPath = 'data';
SavePath = 'data';
tmpfold = struct2cell(dir(GPath))';
CrackModel = tmpfold(3:end,1);
% CrackModel = {'W_Cr0217_1_V3_(Wave_20)_1';'W_Cr0217_1_V3_(Wave_20_3)_1'};
% CrackModel = {'W_Cr0117_1 (Wave_10)_2';'W_Cr0117_1 (Wave_10_3)';'W_Cr0117_1 (Wave_10_3)_1';'W_Cr0117_1 (Wave_10_3_2)';'W_Cr0117_1 (Wave_10_3_3)';'W_Cr0117_1 (Wave_20)';'W_Cr0117_1 (Wave_20_3)';'W_Cr0117_1 (Wave_20_3)_1';'W_Cr0117_1 (Wave_20_3_2)';'W_Cr0117_1+V1 (Wave_10)';'W_Cr0117_1+V1 (Wave_2)';'W_Cr0117_1+V1 (Wave_20)';'W_Cr0117_1+V1 (Wave_20_3)';'W_Cr0117_1+V1 (Wave_5)';'W_Cr0117_1+VV (Wave_10)';'W_Cr0117_1+VV (Wave_10)_1';'W_Cr0117_1+VV (Wave_20)';'W_Cr0117_1+VV (Wave_20_3)';'W_Cr0117_1+VV (Wave_5)';'W_Cr0217_1 (Wave_20)_1';'W_Cr0217_1 (Wave_20_3)_1';'W_Cr0217_1 (Wave_5)_1'};
% CrackModel = {'W_Cr0117_1 (Wave_20)';'W_Cr0217_1+VV_(Wave_20)_1';'W_Cr0217_1_(Wave_20)_2';'W_Cr0217_1_(Wave_20_3)_2';'W_Cr0217_1_(Wave_5)_2';'W_Cr0217_1_V3_(Wave_20)_1'};
% PressureModel = {'1_PS_1';'1_P_1';'1_P_1e';'1_P_1pl';'1_P_2pl';'2_PS_1';'2_P_1';'2_P_1e';'2_P_1pl';'2_P_2pl';'3_PS_1';'3_P_1';'3_P_1e';'3_P_1pl';'3_P_2pl'};


%%%%% Media 1
Name = 'Алевролито-глинистая';
K_a = 0.03050; % модуль сжатия (Мбар=10^11 Па)
M_U = 0.02480; % модуль сдвига (Мбар=10^11 Па)

Rho = 2.4; % плотность (г/см^3);
Rho = Rho*.001/(.01^3); %transfer to kg/m^3
K_a = K_a*1e11; %transfer to H/m^2 3.0500e+09
M_U = M_U*1e11; %transfer to H/m^2 2.4800e+09
Vp0 = sqrt((K_a+4*M_U/3)/Rho); % m/s 1.6275
Vs0 = sqrt((M_U)/Rho); % m/s 1.0165e

jj = 1501;
kk = 1501;

j_fr = jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;
Media.Media1 = struct('Name',Name,'K_a',K_a,'M_U',M_U,'Rho',Rho,'Vp0',Vp0,'Vs0',Vs0,'Source',[j_fr k_fr0],'j_fr',j_fr,'k_fr0',k_fr0,'k_frkk',k_frkk);

%%%%% Media 2
Name = 'Карбонатно-глинисто-кремнистая с переменным содержанием компонентов';
K_a = 0.04540; % модуль сжатия (Мбар=10^11 Па)
M_U = 0.030404; % модуль сдвига (Мбар=10^11 Па)

Rho = 2.4; % плотность (г/см^3);
Rho = Rho*.001/(.01^3); %transfer to kg/m^3 2.4000e+03
K_a = K_a*1e11; %transfer to H/m^2 4.5400e+09
M_U = M_U*1e11; %transfer to H/m^2 3.0404e+09
Vp0 = sqrt((K_a+4*M_U/3)/Rho); % m/s 1.8923e
Vs0 = sqrt((M_U)/Rho); % m/s 1.1255e

jj = 1501;
kk = 1501;

j_fr = jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;
Media.Media2 = struct('Name',Name,'K_a',K_a,'M_U',M_U,'Rho',Rho,'Vp0',Vp0,'Vs0',Vs0,'Source',[j_fr k_fr0],'j_fr',j_fr,'k_fr0',k_fr0,'k_frkk',k_frkk);

%%%%% Media 3
K_a = 0.035290; % модуль сжатия (Мбар=10^11 Па)
M_U = 0.01820; % модуль сдвига (Мбар=10^11 Па)

Name = 'Керогеново-глинисто-кремнистая';
Rho = 2.4; % плотность (г/см^3);
Rho = Rho*.001/(.01^3); %transfer to kg/m^3 2.4000e+03
K_a = K_a*1e11; %transfer to H/m^2 3.5290e+09
M_U = M_U*1e11; %transfer to H/m^2 1.8200e+09
Vp0 = sqrt((K_a+4*M_U/3)/Rho); % m/s  1.5753e+03
Vs0 = sqrt((M_U)/Rho); % m/s 870.8234

jj = 1501;
kk = 1501;

j_fr = jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;
Media.Media3 = struct('Name',Name,'K_a',K_a,'M_U',M_U,'Rho',Rho,'Vp0',Vp0,'Vs0',Vs0,'Source',[j_fr k_fr0],'j_fr',j_fr,'k_fr0',k_fr0,'k_frkk',k_frkk);

% проверь 12й

jRadius = [25 50 100 150 200];
R = 1:5;
for k = 1:size(CrackModel,1)
    
    tmpfold = struct2cell(dir(fullfile(GPath,CrackModel{k})))';
    tmpfold(~cell2mat(tmpfold(:,4)),:) = [];
    PressureModel = tmpfold(3:end,1);

    
    for j = 1:size(PressureModel,1)
        
        for l = 1:5
            fprintf('Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                k,size(CrackModel,1),j,size(PressureModel,1),l,5)
            
            uxpath = fullfile(GPath,CrackModel{k},PressureModel{j},['UX_' num2str(R(l)) '.dat']);
            uypath = fullfile(GPath,CrackModel{k},PressureModel{j},['Uy_' num2str(R(l)) '.dat']);
            ux = (exist(uxpath,'file') ~=0);
            uy = (exist(uypath,'file') ~=0);
            
            if ~ux || ~uy
                continue;
            end
            
            try
                XX = importdata(uxpath);
                Time = XX(:,1);
                XX(:,1) = [];
            catch
                fprintf('No X Data Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                    k,size(CrackModel,1),j,size(PressureModel,1),l,5)
                continue;
            end
            
            try
                YY = importdata(uypath);
                YY(:,1) = [];
            catch
                fprintf('No Y Data Crack %.f / %.f; Pressure %.f / %.f; Radius %.f / %.f; \n',...
                    k,size(CrackModel,1),j,size(PressureModel,1),l,5)
                continue;
            end
            
            if exist(fullfile(GPath,CrackModel{k},PressureModel{j},['XY_' num2str(R(l)) '.dat']),'file')
                Receiver = importdata(fullfile(GPath,CrackModel{k},PressureModel{j},['XY_' num2str(R(l)) '.dat']));
                if isempty(Receiver)
                    Receiver = load(['Receiver_' num2str(R(l)) '.mat']);
                    Receiver = Receiver.Receiver;
                end
                save(['Receiver_' num2str(R(l))],'Receiver')
            else
                Receiver = load(['Receiver_' num2str(R(l)) '.mat']);
                Receiver = Receiver.Receiver;
            end
            
            NPres = str2double(PressureModel{j}(1));
            Nr0 = size(XX,2);
            
            outr = (floor(Nr0/2)-1):(ceil(Nr0/2)+1);
            
            Receiver(outr,:) = [];
            XX(:,outr) = [];
            YY(:,outr) = [];
            
            Nr0 = size(XX,2);
            Ns = min([size(XX,1) size(YY,1) 3000]);
            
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
            
            XYp1(:,1) = Receiver(:,1) - mean(Receiver(:,1));
            XYp1(:,2) = Receiver(:,2) - mean(Receiver(:,2));
            
            v1 = XYp1./repmat(sqrt(sum(XYp1.^2,2)),1,2);
            v2 = ([0 1;-1 0]*v1')';
            
            UR = UX.*repmat(v1(:,1)',Ns,1) + UY.*repmat(v1(:,2)',Ns,1);
            UT = UX.*repmat(v2(:,1)',Ns,1) + UY.*repmat(v2(:,2)',Ns,1);
            
            Model.Crack = CrackModel{k};
            Model.Calculation = PressureModel{j};
            Model.Radius = jRadius(l);
            Model.Receiver = Receiver;
            Model.Media = Media.(['Media' num2str(NPres)]);
            
            Model.Time = Time - Time(1);
            Model.UX = UX;
            Model.UY = UY;
            Model.UR = UR;
            Model.UT = UT;
            Model.TimeVp = (jRadius(l)*10/Model.Media.Vp0) + [0    0.145    2*0.145];
            Model.TimeVs = (jRadius(l)*10/Model.Media.Vs0) + [0    0.145    2*0.145];
            
            Model.v1 = v1;
            Model.v2 = v2;
            
            Model.HodogramVp = nan(Nr,2);
            Model.HodogramVs = nan(Nr,2);
            Model.RadiationPatternVp = nan(Nr,2);
            Model.RadiationPatternVs = nan(Nr,2);
            Model.AmplitudeVp = nan(Nr,1);
            Model.AmplitudeVs = nan(Nr,1);
            Model.T0 = Time(1);
            Model.dt = Time(2) - Time(1);
            
            
            
            
            
%             for jt = 1 : size(Model.UR,2)
%                 datatmp = interp1([1 size(UR,1)],[UR(1,jt) UR(end,jt)],1:size(UR,1),'linear');
%                 Model.UR(:,jt) = UR(:,jt) - reshape(datatmp,[],1);
%                 
%                 datatmp = interp1([1 size(UT,1)],[UT(1,jt) UT(end,jt)],1:size(UT,1),'linear');
%                 Model.UT(:,jt) = UT(:,jt) - reshape(datatmp,[],1);
%                
%             end
            


            
            
            save(fullfile(SavePath,[CrackModel{k} '___' PressureModel{j} '___Radius_' num2str(jRadius(l))]),'Model')
        end
        
        
        
    end
end