clear variables;close all
dt = .002;

t = (0:2047)*dt;
freq = 10;
t0 = 1/freq;

% f1 = sin(t*pi*2*freq).*rectangularPulse(t0,t0+1/freq,t);
signal = @(t,freq,t0) sin((t-t0)*pi*2*freq).*(t>=t0).*(t<=(t0+4/freq));
% signal = @(t,freq,t0) sin(t*pi*2*freq+t0);

load('R.mat');
R = R/max(abs(R(:)));
xx = R(:,1);yy = R(:,2);

al = 30;phi=70;
n = [sin(al*pi/180)*sin(phi*pi/180) cos(al*pi/180)*sin(phi*pi/180) cos(phi*pi/180)];
zz = (-R(:,1)*n(1)/n(3)-R(:,2)*n(2)/n(3));

xlin2 = linspace(min(xx),max(xx),30);
ylin2 = linspace(min(yy),max(yy),30);
[X2,Y2] = meshgrid(xlin2,ylin2);
Z2 = griddata(xx,yy,zz,X2,Y2,'cubic');
% mesh(X2,Y2,Z2,'facecolor','none','edgecolor','b');hold on; 
% plot3([0 n(1)]*max(xx),[0 n(2)]*max(xx),[0 n(3)]*max(xx),'k')
% axis equal;
timecurve = ((zz-min(zz)))+512*dt;
Data = zeros(length(t),length(timecurve));

for k=1:length(timecurve)
    Data(:,k) = signal(t,freq,timecurve(k));
end
Data = Data + rand(size(Data))*max(abs(Data(:)))*.01;

Func2Plot = @(x) repmat(1:size(x,2),size(x,1),1) + x./repmat(max(abs(x)),size(x,1),1)/2;
% plot(Func2Plot(Data),'k')
imagesc(Data);colormap(gray)

