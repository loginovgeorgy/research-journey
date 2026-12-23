%%%% check models number

CrackModel = {'W_Cr0117_1 (Wave_10)_2';'W_Cr0117_1 (Wave_10_3)';'W_Cr0117_1 (Wave_10_3)_1';'W_Cr0117_1 (Wave_10_3_2)';'W_Cr0117_1 (Wave_10_3_3)';'W_Cr0117_1 (Wave_20)';'W_Cr0117_1 (Wave_20_3)';'W_Cr0117_1 (Wave_20_3)_1';'W_Cr0117_1 (Wave_20_3_2)';'W_Cr0117_1+V1 (Wave_10)';'W_Cr0117_1+V1 (Wave_2)';'W_Cr0117_1+V1 (Wave_20)';'W_Cr0117_1+V1 (Wave_20_3)';'W_Cr0117_1+V1 (Wave_5)';'W_Cr0117_1+VV (Wave_10)';'W_Cr0117_1+VV (Wave_10)_1';'W_Cr0117_1+VV (Wave_20)';'W_Cr0117_1+VV (Wave_20_3)';'W_Cr0117_1+VV (Wave_5)';'W_Cr0217_1 (Wave_20)_1';'W_Cr0217_1 (Wave_20_3)_1';'W_Cr0217_1 (Wave_5)_1'};
CalcModel = {'1_PS_1';'1_P_1';'1_P_1e';'1_P_1pl';'1_P_2pl';'2_PS_1';'2_P_1';'2_P_1e';'2_P_1pl';'2_P_2pl';'3_PS_1';'3_P_1';'3_P_1e';'3_P_1pl';'3_P_2pl'};
R = 0:5;
A = nan(length(CalcModel)*length(R),length(CrackModel));
for k = 1:length(CrackModel)
    
    for j = 1:length(CalcModel)
        for l = 1:length(R)
            ux = (exist(fullfile('data',CrackModel{k},CalcModel{j},['UX_' num2str(R(l)) '.dat']),'file') ~=0);
            uy = (exist(fullfile('data',CrackModel{k},CalcModel{j},['Uy_' num2str(R(l)) '.dat']),'file') ~=0);

            A((j-1)*length(R)+l,k) = ux*uy;
        end
    end
end