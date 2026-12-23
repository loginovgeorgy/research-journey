clear variables;close all;

load('Exp_20120610153058360.mat');
C123=SData.Traces(:,[22 23 24]);
C123=C123/max(abs(C123(:)));
% A = @(x) [cos(x) sin(x) 0;-sin(x) cos(x) 0;0 0 1;];
% A = @(x) [cos(x) 0 sin(x);0 1 0;-sin(x) 0 cos(x)];




%%
% A = @(x) [1 0 0;0 cos(x) sin(x); 0 -sin(x) cos(x)];
% S = @(x) [cos(x) sin(x);-sin(x) cos(x)];
% 
% subplot(311)
% plot(C123(:,1),'r');hold on;
% plot(C123(:,2)+1,'g');hold on;
% plot(C123(:,3)+2,'b');hold on;
% axis tight;
% 
% D=zeros(180,1);
% for k=1:180;
%     tmp=C123*A(k*pi/180);
%     [~,sig,~]=svds(tmp);
%     D(k)=sig(1,1)/sig(3,3);
% end
% %%
% [~,iss]=max(D);
% C123t=C123*A(iss*pi/180);
% subplot(312)
% plot(C123t(:,1),'r');hold on;
% plot(C123t(:,2)+1,'g');hold on;
% plot(C123t(:,3)+2,'b');hold on;
% axis tight;
% 
% subplot(313)
% plot(C123t(:,1)-C123(:,1),'r');hold on;
% plot(C123t(:,2)-C123(:,2)+1,'g');hold on;
% plot(C123t(:,3)-C123(:,3)+2,'b');hold on;
% axis tight;
% % C123tmp=C123t(:,[2 3]);
% % D=zeros(180,1);
% % for k=1:180;
% %     tmp=C123tmp*S(k*pi/180);
% %     D(k)=max(abs(tmp(:,1)));
% % end
% % 
% % [~,iss]=max(D);
% % C123t2=C123tmp*S(iss*pi/180);
% % 
% % 
% 
% 
% axis tight;
% subplot(313)
% plot(C123t2(:,1),'g');hold on;
% plot(C123t2(:,2)+1,'b');hold on;
% axis tight;
