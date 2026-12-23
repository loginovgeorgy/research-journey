%% read Uxy data
clear all; close all;

path = 'data';

filenameX = 'UX_0.dat';
filenameY = 'Uy_0.dat';
UX = importdata(fullfile(path,filenameX));
UY = importdata(fullfile(path,filenameY));
T = UX(:,1);
XYp = importdata(fullfile(path,'dat.dat'));
%%
x0 = mean(XYp(:,1));
y0 = mean(XYp(:,2));
XYp1(:,1) = XYp(:,1)-x0;
XYp1(:,2) = XYp(:,2)-y0;
v1 = XYp1./repmat(sqrt(sum(XYp1.^2,2)),1,2);
v2 = ([0 1;-1 0]*v1')';
ij = 1:10:400;


quiver(XYp1(ij,1),XYp1(ij,2),v1(ij,1),v1(ij,2));hold on;
quiver(XYp1(ij,1),XYp1(ij,2),v2(ij,1),v2(ij,2))
axis equal;
%%
Ns0 = size(UX,1);
Nr0 = size(UX,2);

jtime = 1:3000;
jrec = 3:10:Nr0-3;


UR = sqrt(UX.^2+UY.^2);
UT = atan2(UY,UX);
% imagesc(UR(:,3:end-2))
%%
Nc = 1;
NormToData = @(x,s,r,c) x./max(abs(x(:)));
NormToTrace = @(x,s,r,c) x./repmat(reshape(repmat(max(abs(reshape(x,[],r))),c,1),1,[]),s,1);
NormToComponent = @(x,s,r,c) x./repmat(max(abs(x)),s,1);
PlotFunc = @(x,s,r,c) x + repmat(sort(repmat((1:r)/10,1,c)),s,1);

figure;
h1 = axes;
% title('R');hold on;
% h2 = subplot(222);
% title('T');hold on;
% h3 = subplot(223);
% title('X');hold on;
% h4 = subplot(224);
% title('Y');hold on;

WiggleDataX = UX(jtime,jrec);
WiggleDataX = detrend(WiggleDataX);

WiggleDataY = UY(jtime,jrec);
WiggleDataY = detrend(WiggleDataY);

WiggleDataP = UR(jtime,jrec);
WiggleDataP = detrend(WiggleDataP);

WiggleDataS = UT(jtime,jrec);
WiggleDataS = detrend(WiggleDataS);

Ns = size(WiggleDataP,1);
Nr = size(WiggleDataP,2);
WiggleDataP = 3*NormToData(WiggleDataP,Ns,Nr,1);
WiggleDataS = 3*NormToData(WiggleDataS,Ns,Nr,1);

WiggleDataX = 3*NormToData(WiggleDataX,Ns,Nr,1);
WiggleDataY = 3*NormToData(WiggleDataY,Ns,Nr,1);

t = 1:size(WiggleDataP,1);
% for jr = 1:Nr
%     y = WiggleDataX(:,jr)';
%     F_WiggleDraw(y,t,1,jr,h1,[0 0 0],'',[],1)
% 
%     y = WiggleDataS(:,jr)';
%     F_WiggleDraw(y,t,1,jr,h2,[0 0 0],'',[],1)
%     
%     y = WiggleDataX(:,jr)';
%     F_WiggleDraw(y,t,1,jr,h3,[0 0 0],'',[],1)
%     
%     y = WiggleDataY(:,jr)';
%     F_WiggleDraw(y,t,1,jr,h4,[0 0 0],'',[],1)
% end
% hold on;
plot(h1,3*PlotFunc(WiggleDataP,Ns,Nr,1),'k');
% plot(h2,PlotFunc(WiggleDataS,Ns,Nr,1),'k');
% 
% plot(h3,PlotFunc(WiggleDataX,Ns,Nr,1),'k');
% plot(h4,PlotFunc(WiggleDataY,Ns,Nr,1),'k');
% axis([h1,h2,h3,h4],'tight');
drawnow;

% subplot(121)
% imagesc(UX)
% colormap(gray)
% load('XYi.mat');
% 
% subplot(122)
% Xj = XYi(1:2:end);
% Yj = XYi(2:2:end);
% scatter(Xj,Yj,6,1:180,'filled');
% axis equal tight;
% plot(PlotFunc(NormToData(data,Ns,Nr,1),Ns,Nr,1),'k')
