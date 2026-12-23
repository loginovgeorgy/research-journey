clear variables;close all
%% check mean x * mean y == mean(x*y)
a = rand(100,1);
b = rand(100,1);

am =  filter(ones(10,1),1,a);
bm =  filter(ones(10,1),1,b);

abm = filter(ones(10,1),1,a.*b);
ambm = am.*bm;

plot(ambm,'k');hold on;
plot(abm,'r');hold on;