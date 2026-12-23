close all;clear variables
load('calc01.mat');

Time = calc01(:,1);
Time = Time - Time(1);
dt = Time(2)-Time(1);
Data = calc01(:,2:3);

ns = length(Time);
fn = 1/2/dt;

nw = floor(ns/2)+1;
Freq = linspace(0,fn,nw);
Spec = fft(Data);

subplot(311)
plot(Time,Data);
axis tight;

subplot(312)
plot(Freq,abs(Spec(1:nw,:)));
axis tight;

subplot(312)
plot(Freq,abs(Spec(1:nw,:)));
axis tight;