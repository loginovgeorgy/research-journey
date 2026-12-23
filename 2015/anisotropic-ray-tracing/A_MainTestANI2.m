clear variables;
close all;
warning off;

load('Model_360.mat')

% load('Model_360.mat')
Model.Bound=[0 0 1 .21;0 0 1 .31;0 0 1 .51];
Model.Source=[0 0 0];
% % Model.Velocity=[3.1 2.2;...
% %     2.5 1.6;...
% %     2.2 1.5;
% %     2.5 0.5*2.5;...
% %     2 1;...
% %     2.5 1.4];
% Model.Velocity=[2 1.4;...
%     2.5 1.6;...
%     2.2 1.5;
%     2.5 0.5*2.5;...
%     2 1;...
%     2.5 1.4];
% NN=10;
% % Model.Reciever=[.5*ones(NN,1) .5*ones(NN,1) linspace(0,1,NN)'];
% [X,Y,Z]=sph2cart(pi/4,linspace(88,2,NN)*pi/180,1);
% Rec=[X',Y',Z'];
% Model.Reciever=Rec;
% save('Model_360','Model');
tic
options = optimoptions('fminunc','GradObj','off','Algorithm','trust-region','Display','iter','DerivativeCheck','on');
MType='ANI';
Model=F_Rays(Model,options,MType);
toc
% clear variables;
% VM=F_AnisModel([2 1 0.195 -0.22 0.1],181);
%%
% phi=45;thet=45;
% % for thet=1:90
% % A1=(VM.phi(:,:,2)==phi);
% % A2=(VM.thetta(:,:,2)==thet);
% % A3=A2+A1;
% % [I,~]=ind2sub(size(A3),find(A3==2));
% % hold on;plot(thet,length(I),'or')
% % end
% 
% 
% A1=heaviside(VM.phi(:,:,2)-phi*pi/180);
% A2=heaviside(VM.thetta(:,:,2)-thet*pi/180);
% subplot(131)
% imagesc(diff(diff(A1,1,1),1,2))
% subplot(132)
% imagesc((diff(diff(A2,1,1),1,2)))
% subplot(133)
% A3=A2+A1;
% imagesc(A3)
% [I,J]=ind2sub(size(A3),find(A3==2));
% hold on;plot(J,I,'or')
% V=VM.Velray(I,J,2);
