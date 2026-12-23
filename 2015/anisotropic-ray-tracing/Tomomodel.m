%A_Main
clear variables;
close all;

NumR=6;
Model.Velocity=[3 2;4.15 2.3;3 1.5;];
Model.Bound=[];

Model.Source=[...
    (0.5:1:24.5)' zeros(25,1) zeros(25,1);...
    zeros(25,1)+25 (0.5:1:24.5)' zeros(25,1);...
    (24.5:-1:0.5)' 25+zeros(25,1) zeros(25,1);...
    zeros(25,1) (24.5:-1:0.5)' zeros(25,1);]/1000;

Model.Reciever=[...
    (0:1:25)' zeros(26,1) zeros(26,1);...
    zeros(25,1)+25 (1:1:25)' zeros(25,1);...
    (24:-1:0)' 25+zeros(25,1) zeros(25,1);...
    zeros(24,1) (24:-1:1)' zeros(24,1);]/1000;

Model=F_Rays_Properties_ISO(Model);



plot(Model.Reciever(:,1),Model.Reciever(:,2),'or',...
Model.Source(:,1),Model.Source(:,2),'*b')
axis equal;
axis([-1 26 -1 26]/1000);
grid on;
legend('приемники','источники')
xlabel('X, км')
ylabel('Y, км')
