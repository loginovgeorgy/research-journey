% % clear variables;close all;
% % load('Stacks.mat')
% % 
% % intv = 350:700;
% % ns = length(intv);
% % tr1 = Stack_MO(intv,22);
% % tr2 = Stack_MO(intv,21);
% % xcor_tmp = xcorr(tr1,tr2);
% % [xcor_max, i_tmp] = max(abs(xcor_tmp));
% % i_max = ns - i_tmp;
% % subplot(211)
% % plot(tr1,'k');hold on;
% % plot(tr2,'r');
% % 
% % tr2_2 = circshift(tr2,-i_max);
% % if i_max>0
% %     tr2_2(end+i_max+1:end)=0;
% % elseif(i_max<0)
% %     tr2_2(1:abs(i_max))=0;
% % end
% % subplot(212)
% % plot(tr1,'k');hold on;
% % plot(tr2_2,'r');
% % axis tight;

clear variables;close all;
% % % %3D graph for nonuniform_data
% % % x=rand(100,1)*16-8;
% % % y=rand(100,1)*16-8;
% % % r=sqrt(x.^2+y.^2)+eps;
% % % z=sin(r)./r;
% % % %
% % % xlin=linspace(min(x),max(x),33);
% % % ylin=linspace(min(y),max(y),33);
% % % [X,Y]=meshgrid(xlin,ylin);
% % % Z=griddata(x,y,z,X,Y,'cubic');
% % % %
% % % mesh(X,Y,Z); % interpolated
% % % axis tight; hold on
% % % plot3(x,y,z,'.','MarkerSize',15)
% % % %%surf(X,Y,Z)

% load('Stacks_7200.mat');intv = 1:1500;
% f0 = triggerST.eventDetectionTime;
% x = triggerST.receiverCoordinates(:,1);
% y = triggerST.receiverCoordinates(:,2);
% z = triggerST.receiverCoordinates(:,3);

load('00007200.mat')
f0 = eventDetectionTime;
x = receiverCoordinates(:,1);
y = receiverCoordinates(:,2);
z = receiverCoordinates(:,3);
% load('Stacks_7200.mat');
% x = triggerST.PatchXY(1,:);
% y = triggerST.PatchXY(2,:);
% f0 = triggerST.iTau0; 
f0 = f0 - min(f0);
% z1 = round((z1 - min(z1))/.002);
% f0 = round(f0/.002);

x = x - mean(x);
y = y - mean(y);
% v1 = [mean(x) mean(y) 9820];
v1 = [-400 0 10000 12500];
f2 = hyperbola(x,y,z,v1);
figure;plot(f2);hold on;plot(f0)

v0 = [rand(1,3) 1000];
m0 = [mean(x) mean(y) 10000 12500];
tic
v2 = fminunc(@M_hyperbola,m0,[],x,y,z,f0);
toc
v3 = fminsearch(@(v) M_hyperbola(v,x,y,z,f0),m0);
tic
v4 = lsqnonlin(@M_hyperbola,m0,[],[],[],x,y,z,f0);
toc

f_fminunc = (hyperbola(x,y,z,v2));
f_fminsearch = (hyperbola(x,y,z,v3));
f_lsqnonlin = (hyperbola(x,y,z,v4));

f_fminunc = f_fminunc - min(f_fminunc);
f_fminsearch = f_fminsearch - min(f_fminsearch);
f_lsqnonlin = f_lsqnonlin - min(f_lsqnonlin);
% subplot(211)
% xlin=linspace(min(x),max(x),33);
% ylin=linspace(min(y),max(y),33);
% [X,Y]=meshgrid(xlin,ylin);
% Z2 = (hyperbola(X,Y,v2));
% surf(X,Y,Z2);hold on;
% plot3(x,y,f0,'ok')
% subplot(212)

% f0 = round((f0 - min(f0))/.002);
% f_lsqnonlin = round((f_lsqnonlin - min(f_lsqnonlin))/.002);
% f_fminsearch = round((f_fminsearch - min(f_fminsearch))/.002);
% f_fminunc = round((f_fminunc - min(f_fminunc))/.002);
% f0 = f0 - min(f0);

subplot(311)
plot(f0,'k');hold on;
plot(f_fminunc,'r');hold on;
subplot(312)
plot(f0,'k');hold on;
plot(f_fminsearch,'b');hold on;
subplot(313)
plot(f0,'k');hold on;
plot(f_lsqnonlin,'g');hold on;
disp(sum((f0(:)-f_fminunc(:)).^2))
title('black - f0; red -fminunc; blue - fminsearch; green - lsqnonlin')