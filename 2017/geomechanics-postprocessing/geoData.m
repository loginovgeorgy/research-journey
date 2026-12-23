%% read Uxy data
clear all; close all;

rho = 2.4*1000/(1e-6);
K_a = 0.03050*10e11;
M_U = 0.02480*10e11;

jj = 1501;
kk = 1501;

j_fr=jj/2+1;
k_fr0 = (kk*2)/5;
k_frkk = (kk*3)/5;
               
vs = sqrt(M_U/rho);
radius = 4;
% path = 'data';
% path = 'data';
% path = 'data';
% path = 'data';
% path = 'data';
% path = 'data';
% path = 'data';
path = 'data';
% path = 'data';
% path = 'data';

XX = importdata(fullfile(path,['UX_' num2str(radius) '.dat']));
YY = importdata(fullfile(path,['Uy_' num2str(radius) '.dat']));
XX(:,1) = [];
YY(:,1) = [];
Rec = importdata(fullfile(path,['XY_' num2str(radius) '.dat']));


XYp1(:,1) = Rec(:,1) - mean(Rec(:,1));
XYp1(:,2) = Rec(:,2) - mean(Rec(:,2));

Rad = max(sqrt(sum(XYp1.^2,2)));
v1 = XYp1./repmat(sqrt(sum(XYp1.^2,2)),1,2);
v2 = ([0 1;-1 0]*v1')';

% ij = 1:10:20;
% quiver(XYp1(ij,1),XYp1(ij,2),v1(ij,1),v1(ij,2));hold on;
% quiver(XYp1(ij,1),XYp1(ij,2),v2(ij,1),v2(ij,2))
% axis equal;

XR = sqrt(XX.^2+YY.^2);

Ns = size(XX,1);
Nr0 = size(XX,2);
% RR = XX.*repmat(v1(:,1)',Ns,1) - YY.*repmat(v1(:,2)',Ns,1);
% TT = XX.*repmat(v1(:,2)',Ns,1) + YY.*repmat(v1(:,1)',Ns,1);

RR = XX.*repmat(v1(:,1)',Ns,1) + YY.*repmat(v1(:,2)',Ns,1);
TT = XX.*repmat(v2(:,1)',Ns,1) + YY.*repmat(v2(:,2)',Ns,1);

XX22 = RR.*repmat(v1(:,1)',Ns,1) + TT.*repmat(v2(:,1)',Ns,1);
YY2 = RR.*repmat(v1(:,2)',Ns,1) + TT.*repmat(v2(:,2)',Ns,1);
%%
close all
jrec = unique(round(linspace(1,Nr0-1,20)));
jtime = 500:2500;

RR2 = RR(jtime,jrec);
TT2 = TT(jtime,jrec);
XX2 = XX(jtime,jrec);
YY2 = YY(jtime,jrec);
XX222 = XX22(jtime,jrec);
% RR2 = detrend(RR2,'constant');
% TT2 = detrend(TT2,'constant');
% YY2 = detrend(YY2,'constant');
% XX2 = detrend(XX2,'constant');

% RR2 = detrend(RR2);
% TT2 = detrend(TT2);
% YY2 = detrend(YY2);
% XX2 = detrend(XX2);

Ns = size(RR2,1);
Nr = size(RR2,2);
K = 1;
A = 20;
PlotFunc = @(x,s,r,c) x + repmat(sort(repmat((1:r),1,c)),s,1);

subplot(231)
% ij = 1:10:20;
quiver(Rec(jrec,1),Rec(jrec,2),v1(jrec,1),v1(jrec,2));hold on;
quiver(Rec(jrec,1),Rec(jrec,2),v2(jrec,1),v2(jrec,2))
plot([j_fr,j_fr],[k_fr0 k_frkk],'r')
for k = 1:length(jrec)
   text(Rec(jrec(k),1),Rec(jrec(k),2),num2str(k),'horizontalalignment','center');
end
axis tight equal;
% axis([1 jj 1 kk]);

subplot(2,3,[2 5])
% plot(K*PlotFunc(A*RR2,Ns,Nr,1),'k');hold on;
% plot(K*PlotFunc(A*TT2,Ns,Nr,1),'r');hold on;
plot(K*PlotFunc(A*XX2,Ns,Nr,1),'k');hold on;
plot(K*PlotFunc(A*XX222,Ns,Nr,1),'r');hold on;
title('RT')
set(gca,'ytick',1:Nr)
axis tight;

% subplot(2,3,[3 6])
% plot(K*PlotFunc(A*XX2,Ns,Nr,1),'k');hold on;
% plot(K*PlotFunc(A*YY2,Ns,Nr,1),'r');hold on;
% set(gca,'ytick',1:Nr)
% title('XY')
% axis tight;


jtp = 410:775;
jts = 1215:1680;
RR3 = (RR2(jtp,:));
TT3 = (TT2(jts,:));
% for k = 1:size(TT3,2)
%    RR3(:,k) = RR3(:,k) - interp1([1 length(RR3(:,k))],RR3([1 end],k),1:length(RR3(:,k)),'linear')';
%    TT3(:,k) = TT3(:,k) - interp1([1 length(TT3(:,k))],TT3([1 end],k),1:length(TT3(:,k)),'linear')';
% end
% Ap = max(abs(RR3))';
% As = max(abs(TT3))';

Ap = abs(RR2(514,:))';
As = abs(TT2(1368,:))';

Rp = [Ap.*v1(jrec,1) Ap.*v1(jrec,2)];

subplot(2,3,[3 6])
plot(K*PlotFunc(A*RR3,size(RR3,1),size(RR3,2),1),'k');hold on;
plot(K*PlotFunc(A*TT3,size(TT3,1),size(TT3,2),1),'r');hold on;
set(gca,'ytick',1:Nr)
title('XY')
axis tight;

% Ap = abs(max(detrend(RR2(jtp,:),'linear')))';
% As = abs(max(detrend(TT2(jts,:),'linear')))';
subplot(234)
for k = 1:size(Rp,1)
   text(Rp((k),1),Rp((k),2),num2str(k),'horizontalalignment','center');hold on;
end

plot(Rp(:,1),Rp(:,2));hold on;
plot(As.*v1(jrec,1),As.*v1(jrec,2))
axis equal;
