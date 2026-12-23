function Model=F_Build_Model_Test(type)
Model.Velocity=[3 2;];
NumR=6;
switch type
    case 'SS'
        Dep=-.3;
        Model.Source=[.31 .31 Dep];
        Model.Reciever=[linspace(.5,.5,NumR)' linspace(.0,.3,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'SL'
        Dep=-.3;
        X=(.27:.01:.49)';
        Model.Source=[X .27*ones(length(X),1) zeros(length(X),1)+Dep];
        Model.Reciever=[linspace(.5,.5,NumR)' linspace(.0,.3,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'SA'
        Dep=0;
        NumS=30;
        sY=linspace(0,1.99,NumS);
        [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        Model.SX=sX;
        Model.SY=sY;
        Model.SZ=zeros(size(sY))+Dep;
%         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
    case 'WA'
        Dep=0;
        NumS=30;
        sY=linspace(0,1.99,NumS);
        [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        Model.SX=sX;
        Model.SY=sY;
        Model.SZ=zeros(size(sY))+Dep;
%         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
    case 'SA_100'
        Dep=-.1;
        NumS=30;
        sY=linspace(0,1.99,NumS);
        [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        Model.SX=sX;
        Model.SY=sY;
        Model.SZ=zeros(size(sY))+Dep;
        
%         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;repmat([.25 1 0],10,1)];
    case 'WA_100'
        Dep=-.1;
%         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        NumS=30;
        sY=linspace(0,1.99,NumS);
        [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        Model.SX=sX;
        Model.SY=sY;
        Model.SZ=zeros(size(sY))+Dep;
%         Model.Source=[sX(:) sY(:) zeros(size(sX(:),1),1)+Dep];
        
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;repmat([.25 1 0],10,1)];
    case 'SA_300'
        Dep=-.3;
        NumS=30;
        sY=linspace(0,1.99,NumS);
        [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        Model.SX=sX;
        Model.SY=sY;
        Model.SZ=zeros(size(sY))+Dep;
%         Model.Source=[sX(:) sY(:) zeros(size(sX(:),1),1)+Dep];
        %         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;repmat([.25 1 0],10,1)];
    case 'WA_300'
        Dep=-.3;
        NumS=30;
        sY=linspace(0,1.99,NumS);
        [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        Model.SX=sX;
        Model.SY=sY;
        Model.SZ=zeros(size(sY))+Dep;

%         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;repmat([.25 1 0],10,1)];
end
end