function Model=F_Build_Model(varargin)
Model.key='ISO';
Dep=-.1;

% Model.Source=[0 0 3.570; 0 0 3.8729;];
% Model.Source=nan(2,3);
Model.Velocity=[3 2;4.15 2.3;3 1.5;];

% tmp=load('RasprKosa.mat');
type=varargin{2};
% NumR=20;
% D=100;
% Model.Reciever(:,1)=D*cos(linspace(0,2*pi,NumR))';
% Model.Reciever(:,3)=D*sin(linspace(0,2*pi,NumR))';
% Model.Reciever(:,2)=0;
%
% Model.Source(:,1)=D*cos(linspace(0,2*pi,NumR))';
% Model.Source(:,3)=D*sin(linspace(0,2*pi,NumR))';
% Model.Source(:,2)=0;
NumR=6;
%short array

switch type
    case '1source'
        Dep=-.3;
        Model.Source=[.31 .31 Dep];
        Model.Reciever=[linspace(.5,.5,NumR)' linspace(.0,.3,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'line'
        Dep=-.3;
        X=(.27:.01:.49)';
        Model.Source=[X .27*ones(length(X),1) zeros(length(X),1)+Dep];
        Model.Reciever=[linspace(.5,.5,NumR)' linspace(.0,.3,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'shortArray'
        Dep=0;
        Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
    case 'wideArray'
        Dep=0;
        Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
    case 'shortArray_w100'
        Dep=-.1;
        Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'wideArray_w100'
        Dep=-.1;
        Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        %         NumS=30;
        %         sY=linspace(0,1.99,NumS);
        %         [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        %         Model.Source=[sX(:) sY(:) zeros(size(sX(:),1),1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'shortArray_w300'
        Dep=-.3;
                NumS=30;
                sY=linspace(0,1.99,NumS);
                [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
                Model.Source=[sX(:) sY(:) zeros(size(sX(:),1),1)+Dep];
%         Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;linspace(0,.300,NumR)' linspace(2,2,NumR)'  zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
    case 'wideArray_w300'
        Dep=-.3;
        %         NumS=30;
        %         sY=linspace(0,1.99,NumS);
        %         [sX,sY]=meshgrid(0:(sY(2)-sY(1))*.4:.49,sY);
        %         Model.Source=[sX(:) sY(:) zeros(size(sX(:),1),1)+Dep];
        Model.Source=[linspace(0,.3,5)' linspace(.3,.0,5)' zeros(5,1)+Dep];
        Model.Reciever=[linspace(.5000,.5000,NumR)' linspace(.0,.30,NumR)' zeros(NumR,1)+Dep;];
        Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];
        Model.Reciever=[Model.Reciever;.25 1 0];
end
%wide array
% Model.Reciever=[Model.Reciever;[0 linspace(0.05,.4500,4) .5]' [1.6 linspace(2,2,4) 1.6]' zeros(NumR,1)+Dep];

%surf geophone
% Model.Reciever=[Model.Reciever;.25 1 0];

Model.Bound=[];
% Model.key='ISO';
% % Model.Source=[.0,.0 0;];
% Model.Source=[linspace(-.050,.150,5)' linspace(.150,-.050,5)' zeros(5,1)];
% % NumR=20;
%
% % alfa=45*pi/180;
% % betta=linspace(2,60,NumR)'*pi/180;
% % Model.Reciever=[sin(betta)*cos(alfa), sin(betta)*sin(alfa), cos(betta)];
% % NumR=10;
% Model.Reciever=[];
% % Model.Reciever=[Model.Reciever;linspace(.500,.500,NumR)' linspace(.500,.500,NumR)'  linspace(0,.300,NumR)';];
% Nr0=5;
% L0=.200;
% phi=linspace(1,160,5)*pi/180;
% R=linspace(-L0,L0,Nr0)';
% for k= 1:length(phi)
%     Model.Reciever=[Model.Reciever;R*cos(phi(k))-.5 R*sin(phi(k))-.5 2+zeros(size(R))];
% end
%
% Model.Velocity=[4 2;3 1.5;4 1.5;2.6 2;2.7 1.2 ;4 1.6 ];
% Model.Bound=[];
% % Model.Bound=[...
% %     0 0 1 .05;...
% %     0 0 1 .07;...
% %     0 0 1 .1;...
% %     0 0 1 .2;
% %     0 0 1 .25;];
% % Model.Bound=[...
% %     0 0 1 .1;...
% %     0 0 1 .5;];
if strcmp(Model.key,'ANI')
    %     qur=720;
    %     disp('Build model');
    %     path=varargin{1};
    %     ANI=[2.200, 1.500, .195,0,.0];
    %     Cij = thomsen2Cij(ANI);
    %     fid=fopen(fullfile(path,...
    %         'matrix_Cij.txt'),'w');
    %     fprintf(fid,'%d\n',Cij);
    %     fprintf(fid,'%d\n',3.14/qur);
    %     fclose(fid);
    Model.VelModel = ReadModelFromFiles(path);
end

% a=-20:20;
%
% X=[a';20*ones(39,1);flipud(a');-20*ones(39,1)]/1000;
% Y=[-20*ones(41,1);a(2:end-1)';20*ones(41,1);flipud(a(2:end-1)');]/1000;
%
% Model.Reciever=[X Y zeros(size(X))];
%
% Model.Source=Model.Reciever;
% Model.Bound=[];
% Model.Velocity=[3 2;4.15 2.3;3 1.5;];
end




%
%
%
