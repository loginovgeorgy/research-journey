%A_Main
clear variables;
close all;
warning off;
% typeS={'shortArray'};
% type='wideArray';
% typeS={'SA';'SA_100';'SA_300';'WA';'WA_100';'WA_300'};
typeS={'SA_300'};

for k=1:length(typeS)
    clear Model;
    type=typeS{k};
  
    IterNum=50;
    rng(0,'twister');
    Tnoise=.0015;  
    R0=1;
    
    Model=F_Build_Model_Test(type);
    NSx=size(Model.SX,1);
    NSy=size(Model.SX,2);
    
    tempSou=zeros(3,NSx,NSy,IterNum);
    tempSX0=zeros(3,NSx,NSy,IterNum);
    tempFval=zeros(NSx,NSy,IterNum);
    
%     options=optimset('fminunc');
    options=optimset('fminsearch');
    options.Display='off';
    
    disp(['Start ' type]);tic;
    Reciever=Model.Reciever;
    SX=Model.SX;
    SY=Model.SY;
    SZ=Model.SZ;
    parfor k=1:IterNum
        for xj=1:NSx
            for yj=1:NSy
                Sou=[SX(xj,yj) SY(xj,yj) SZ(xj,yj)];
                TimeObs =F_Rays_Properties_ISO(Reciever,Sou);
                TimeObs = TimeObs+Tnoise.*randn(size(TimeObs));
                Sou0=R0.*randn(1,3);
                [x,fval]= fminsearch(@M_Inversion_ISO,Sou0,options,Reciever,TimeObs);
                tempSou(:,xj,yj,k)=x;
                tempSX0(:,xj,yj,k)=Sou0;
                tempFval(xj,yj,k)=fval;
            end
        end
    end
    toc
    disp(['finished '  type])
    save([type '_separate'],'Model','Tnoise','R0','IterNum','tempFval','tempSou','tempSX0');
end