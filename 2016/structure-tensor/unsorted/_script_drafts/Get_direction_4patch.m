% 2D

clear variables;
close all;

wind = 40; 
dy = 6000*.002;
dx = dy;
Ns = 500;
nr = 500;
X = (1:nr)*dx;

[XX,YY] = meshgrid(X,(0:Ns-1)*dy);

Sou = [0 0 0]; 
Gen_SData(Ns,X,zeros(size(X)),zeros(size(X)),Sou);
load('Experiment_Data.mat');

% data1  = Data;
% Sou = [nr*dx 0 0]; 
% Gen_SData(Ns,X,zeros(size(X)),zeros(size(X)),Sou);
% load('Experiment_Data.mat');
% 
% Data = Data + data1;
Y = (0:Ns-1)*dy;

tmp = (reshape(Data,[],nr));
[dfdx,dfdy] = gradient(tmp,dx,dy);

T = [mean(dfdx.*dfdx,2) mean(dfdx.*dfdy,2) mean(dfdy.*dfdy,2)];
T = filter(ones(wind,1),1,T)/wind;
S = mean(Data,2);


evecMax = nan(2,Ns);
evecMin = nan(2,Ns);
evalMax = nan(1,Ns);
evalMin = nan(1,Ns);
thetaMax = nan(1,Ns);
thetaMin = nan(1,Ns);
vecs = [1 2];
for itt = 1:Ns
    tmp = [...
        T(itt,1) T(itt,2);...
        T(itt,2) T(itt,3);];
    
    [~, val, vec] = svd(tmp);
    
    
    valtmp = [val(1,1); val(2,2);];
    [~,ind1] = max(valtmp);
    ind2 = vecs(vecs~=ind1);
    
    thetaMax(itt) = atan2(vec(2,ind1),vec(1,ind1));
    thetaMin(itt) = atan2(vec(2,ind2),vec(1,ind2));
    
    if ([1 0]*vec*[1;0])<0
        vec = -vec;
    end
    
    vectmp = reshape(vec,[],1);
   

    evecMax(:,itt) = vectmp((ind1-1)*2+1:ind1*2);
    evecMin(:,itt) = vectmp((ind2-1)*2+1:ind2*2);
    evalMax(itt) = valtmp(ind1);
    evalMin(itt) = valtmp(ind2);
    

end


% figure;
% subplot(311)
% plot(thetaMax*180/pi,'k');hold on;
% plot(thetaMin*180/pi,'b');hold on;
% axis tight;
% subplot(312)
% plot(evalMax,'k');hold on;
% plot(evalMin,'b');hold on;
% axis tight;
% 
% subplot(313)
% plot(evalMax./evalMin,'r');hold on;
% % plot(evalMin,'b');hold on;
% axis tight;
%%
% figure;
% x = 1:nr;
% y = 1:Ns;
% imagesc(Data);hold on;
% th = 10;
% 
% % t = round(159 + x*atan(thetaMax(159)));
% x = 1:nr;
% t = round(159 + x*atan(170*pi/180));
% x(t>Ns) = [];
% t(t>Ns) = [];
% plot(x,t,'linewidth',5);
% axis equal;


% d = reshape(Data,[],1);
% trace = zeros(Ns,1);
% for j = 1:Ns
%     
%     
%     
%     x = 1:nr;
%     t = round(j + x*atan(thetaMax(j)));
%     x(t>Ns) = [];
%     t(t>Ns) = [];
%     ind = (x-1)*Ns + t;
%     trace(j) = sum(Data(ind));
%     
% end
% plot(trace);hold on
% plot(S)
% figure;
% rho=40;
% imagesc(1,Y,S);hold on;
% for itt = 1:40:Ns
%             
%             u1 = evecMax(1,itt)*rho;
%             v1 = evecMax(2,itt)*rho;
%             
%             u2 = evecMin(1,itt)*rho;
%             v2 = evecMin(2,itt)*rho;
%             
%             quiver(1,Y(itt),u1,v1,'Color','k','MaxHeadSize',.001)
%             quiver(1,Y(itt),u2,v2,'Color','b','MaxHeadSize',.001)
%             plot(0,S(itt),'or','markeredgecolor','r','markerfacecolor','r','markersize',1)
% end
% axis equal
% set(gca,'xlim',[-6 6])