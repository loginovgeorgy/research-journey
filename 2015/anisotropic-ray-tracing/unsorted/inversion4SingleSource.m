%A_Main
clear variables;
close all;
warning off;
% typeS={'shortArray'};
% type='wideArray';
typeS={'SA';'SA_100';'SA_300';'WA';'WA_100';'WA_300'};
% typeS={'SA_300'};

type='SS';

IterNum=50;
rng(0,'twister');
Tnoise=.0015;
R0=1;

Model=F_Build_Model_Test(type);

tempSou=zeros(3,IterNum);
tempSX0=zeros(3,IterNum);
tempFval=zeros(IterNum);

% options=optimset('fminunc');
options=optimset('fminsearch');
options.Display='off';

disp(['Start ' type]);tic;
Reciever=Model.Reciever;

Dep=-.3;      
Sou=[.31 .31 Dep];

TimeObs =F_Rays_Properties_ISO(Reciever,Sou);
TimeObs = TimeObs+Tnoise.*randn(size(TimeObs));
parfor k=1:IterNum
    Sou0=R0.*randn(1,3);
%     [x,fval]= fminunc(@M_Inversion_ISO,Sou0,options,Reciever,TimeObs);
    [x,fval]= fminsearch(@M_Inversion_ISO,Sou0,options,Reciever,TimeObs);
    tempSou(:,k)=x;
    tempSX0(:,k)=Sou0;
    tempFval(k)=fval;
end
toc
disp(['finished '  type])
save([type],'Model','Tnoise','R0','IterNum','tempFval','tempSou','tempSX0');