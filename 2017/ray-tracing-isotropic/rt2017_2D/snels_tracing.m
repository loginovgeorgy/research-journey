clear variables;close all;

dx = .1;
x0 = 0;
xn = 3000;
x = x0:dx:xn;
nx = length(x);

f = 0.003;
Z = -1000+150*sin(pi/2+f*x);

interface = 5;
% Z = zeros(size(x)) - 50;
% Z(10:end) = -30;

sou = [1500 -500];
alpha = linspace(0,pi,10);

nr = size(rec,1);

vp = [2000 2000];
horizon = struct('dx',dx,'nx',nx,'x0',x0,'Z',Z(:));