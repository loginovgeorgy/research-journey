%A_Main
clear variables;
close all;

% typeS={'shortArray'};
% type='wideArray';
% typeS={'shortArray';'wideArray';'shortArray_w100';'wideArray_w100';'shortArray_w300';'wideArray_w300'};
% typeS={'shortArray_w300'};
% typeS={'shortArray_w300';'wideArray_w300'};
typeS={'shortArray';'wideArray'};
% type='shortArray_w100';
% type='wideArray_w100';
% type='shortArray_w300';
typeS={'line'};
for k=1:length(typeS)
warning('off');
clear Model;
type=typeS{k};
Model=F_Build_Model(path,type);

Model=F_Rays_Properties_ISO(Model);
%%
% disp('Ray Tracing')IterNum
IterNum=400;
tic;

rng(0,'twister');
Tnoise=.0015;
b=0;
TimeOr=Model.Time;
Model.Time = TimeOr+Tnoise.*randn(size(TimeOr)) + b;
options=optimset('fminunc');
% options=optimset('fminsearch');
options.Display='off';
tempSou=[];

x01=-.2;
% x02=1;
x02=1;
% A=eye(size(Model.Source,1)*3,size(Model.Source,1)*3);
% b=zeros(size(Model.Source,1)*3,1);
% b(1:3:end)=1;
tempFval=[];
tempSouX0=[];
parfor k=1:IterNum
    Sou0=x02.*randn(size(Model.Source,1)*3,1);
    %      Sou0=x01 + (x02-x01).*rand(size(Model.Source,1)*3,1);
    %     Sou0=zeros(size(Model.Source,1)*3,1);
    %     T0i=rand(size(Model.Source,1),1);
    
    %     Sou0=rand(size(Model.Source,1)*3,1);
    %     disp('Inv')
        [x,fval]= fminunc(@M_Inversion,Sou0,options,Model);
%     [x,~]= fminsearch(@M_Inversion,Sou0,options,Model);
    %     [x,~]=fmincon(@M_Inversion,Sou0,A,b,[],[],[],[],[],options,Model);
    %     [x,fval(IterNum)]= fminsearch(@M_Inversion,Sou0,options,Model);
    x1=reshape(x(1:size(Model.Source,1)*3),size(Model.Source,1),3);
    tempSou=[tempSou; x1 ];
    tempFval=[tempFval;fval];
    tempSouX0=[tempSouX0; Sou0 ];
    %     Tinv(k,:)=x(size(Model.Source,1)*3+1:end)';
    %     drawnow;
    %     plot3(x(:,1),x(:,2),x(:,3),'ob')
    disp(k);
    %     tempSou=reshape(x,size(Model.Source,1),3);
end
toc
Ns=size(Model.Source,1);
XS=nan(size(Model.Source,1),3,IterNum);
for j=1:IterNum
    XS(:,:,j)=tempSou(((j-1)*Ns+1):(Ns*j),:);
end
sigma=mean(std(XS,1,3),2);
%%
Plot_Model(Model);
plot3(tempSou(:,1),tempSou(:,2),tempSou(:,3),'ob')%%
% save([type ],'tempSou','sigma','Model','Tnoise','x02','x01','IterNum','tempFval','tempSouX0');
end
% %%
% close all
% 
% NumS=30;
% sY=linspace(0,1.99,NumS);
% [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
% Model.Source=[sX(:) sY(:) zeros(size(sX(:),1),1)];
% Sig2=reshape(sigma,size(sX));
% surf(sX,sY,zeros(size(sX)),Sig2);hold on;
% plot3(Model.Reciever(:,1),Model.Reciever(:,2),Model.Reciever(:,3),'^k','markerfacecolor','k','markersize',15);hold on;
% grid on;
% axis equal