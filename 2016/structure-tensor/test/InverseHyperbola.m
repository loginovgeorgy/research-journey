clear variables; close all;
load('Stacks_2436.mat')
dt = .002;
load('tshift_st1_2436.mat');

% m0 = [mean(x) mean(y) 10000 12500*.002];
% FMIN = @(m,xyz,f0,dt) fminsearch(@(m) M_hyperbola(m,xyz,f0,dt),m);
FMIN = @(m,xyz,f0,dt) fminunc(@M_hyperbola,m,[],xyz,f0,dt);
% FMIN = @(m,xyz,f0,dt) lsqnonlin(@M_hyperbola,m,[],[],[],xyz,f0,dt);


% [x,y] = meshgrid(linspace(-1000,1000,100));
% x = linspace(-1000,1000,100); 
% x = x(:);
% xyz = [x zeros(size(x)) zeros(size(x))];
% m_st = [400 0 1000 2000];
% f0 = hyperbola(xyz,m_st);
% % f0 = f0-f0(10);
% % f0 = triggerST.iTau0;
% % xyz = triggerST.PatchXYZ';
% % 
% m0 = [mean(xyz(:,1)) mean(xyz(:,2)) 1000 1000];
% [m_st, teemp] = FMIN(m0,xyz,f0,dt);
% % 
% f_st = hyperbola(xyz,m_st);
% pat = 1:40;
% pat([6 8 20]) = [];
% pat = [10 12 16 17 19 21:26 28 29 31 32 34 35 38 39 40];
% pat = [2 5 6 8 10 12 14 16 17 18 19 20 21:26 28 29 31 32 33 34 35 36 37 38 39 40];
pat = [10 12 14 16 17 19 21:26 28 29 31 32 34 35 38 39 40];
tshift_mov = triggerST.iTau0;
tshift_mov = round((tshift_mov - min(tshift_mov))/dt);

f0 = tshift_st1;
% f0 = f0 - min(f0);
xyz = triggerST.PatchXYZ';
fff = tshift_mov+60*(2*rand(size(tshift_mov))-1);


fff = fff(pat);
% tshift_mov = tshift_mov(pat);
tshift_st1 = tshift_st1 - tshift_st1(29);
f0 = tshift_st1(pat);

% f0 = f0 - min(f0);
xyz1 = xyz(pat,:);

m0 = [mean(xyz(:,1)) mean(xyz(:,2)) 10000 12500];
m_st = FMIN(m0,xyz1,f0,dt);
f3 = hyperbola(xyz,m_st);
f3 = round((f3 - min(f3))/dt);
f3 = f3 - f3(29);
% f3 = f3(pat);
% plot(fff,'k');hold on;
% plot(pat,f3,'r');hold on;
plot(f3,'r');hold on;
% plot(tshift_st1,'k');hold on;
plot(tshift_mov-tshift_mov(29),'g');hold on;
plot(pat,f0,'ok');hold on;
% plot(tshift_st1,'b');hold on;
set(gca,'xtick',1:40,'xgrid','on')

figure;

plot(xyz(:,1),xyz(:,2),'^r');hold on;
plot(xyz1(:,1),xyz1(:,2),'^k');hold on;
for k = 1:40;
    text(xyz(k,1),xyz(k,2),num2str(k));hold on;
end
temp = abs(f3(:)-tshift_st1(:));
% figure;plot(temp);hold on;plot(pat,temp(pat),'or');plot([1 40],[1 1]*2*median(temp));set(gca,'xtick',1:40,'xgrid','on')
