clear variables;close all;
load('Rec_5.mat');
interval = [1:70 120:180];

Receiver = Rec(interval,:); %[x,y]

XYp1(:,1) = Receiver(:,1) - mean(Receiver(:,1));
XYp1(:,2) = Receiver(:,2) - mean(Receiver(:,2));
v1 = XYp1./repmat(sqrt(sum(XYp1.^2,2)),1,2);
v2 = ([0 1;-1 0]*v1')';

rho = 2.4;
K_a = 0.03050; % модуль сжатия (Мбар=10^11 Па)
M_U = 0.02480; % модуль сдвига (Мбар=10^11 Па)

jj = 1501;
kk = 1501;

j_fr = jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;

VP0 = sqrt((K_a+4*M_U/3)/rho);
VS0 = sqrt((M_U)/rho);

Source = [j_fr k_fr0]; %[x,y]
Velocity = [VP0 VS0];

% M0 = [0 1;1 0;]*(-1/sqrt(2));
tmp = rand(3,1);
M0 = [tmp(1) tmp(2);tmp(2) tmp(1)];
Model = struct('Source',Source,...
    'Receiver',Receiver,...
    'rho',rho,'Velocity',Velocity,'M0',M0);
[UXYp,UXYs,Ap,As,Rp,Rs,UXYp2,UXYs2,m0] = F_ISO_AMG(Model);

% RRp = UXYp(:,1).*v1(:,1) + UXYp(:,2).*v1(:,2);
% TTp = UXYp(:,1).*v2(:,1) + UXYp(:,2).*v2(:,2);
% 
% UXYp3 = [RRp.*v1(:,1) + TTp.*v2(:,1) ...
%  RRp.*v1(:,2) + TTp.*v2(:,2)];

RFp = [Ap.*v1(:,1) Ap.*v1(:,2)]; % radiation func p
RFs = [As.*v1(:,1) As.*v1(:,2)]; % radiation func s

D_linear = [UXYp2;UXYs2]; % observed data
A = [Rp;Rs]; % observation design response

%%%% least-squares inversion
MI_linear = pinv(A'*A)*(A')*D_linear;

%%%% minimization inversion with PS
xp = lsqnonlin(@MPS_Inversion,rand(3,1),[],[],[],Model,[UXYp;UXYs]);
% VelocityI_lsqnonlin = [VP0 xp(4)];
MI_lsqnonlin = xp(1:3);

disp([m0 MI_linear MI_lsqnonlin])

% 

plot(RFp(:,1),RFp(:,2),'b');hold on;
plot(RFs(:,1),RFs(:,2),'r');hold on;

% plot(Rec(:,1),Rec(:,2),'b');hold on;
% plot([j_fr j_fr],[k_fr0 k_frkk],'b');hold on;
% plot(UXYp(:,1),UXYp(:,2),'b');hold on;
% plot(UXYs(:,1),UXYs(:,2),'r');hold on;
% axis equal;
