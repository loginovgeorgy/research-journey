% pos = get(0,'screensize');
close all;
nx1=256;
nx2=256;
gsr = 1;
sigma = 5;wsize = 40;

x1 = (-nx1/2:nx1/2-1)/nx1;
x2 = (-nx2/2:nx2/2-1)/nx2;
dx1 = x1(2)-x1(1);
dx2 = x2(2)-x2(1);
[X1,X2]=meshgrid(x1, x2);
angles=30;am=1;f=0*X1;
omega=30;decay=150;

xx1=X1*cos(angles*pi/180)-X2*sin(angles*pi/180);
xx2=X1*sin(angles*pi/180)+X2*cos(angles*pi/180);
f=f+am*real(exp(-.10*xx1.^2-decay*xx2.^2 + omega*2*pi*1i*xx2));
f=f/abs(max(f(:))); f=f+0.0*randn(size(f));


figure('color',[1 1 1],'position',[1          31        1920         973]);
AXES(1) = axes('Units','Pixels','position',[80 80 800 800]);
AXES(2) = axes('Units','Pixels','position',[940 80 200 800]);
AXES(3) = axes('Units','Pixels','position',[1190 80 200 800]);
AXES(4) = axes('Units','Pixels','position',[1450 80 200 800]);
AXES(5) = axes('Units','Pixels','position',[1710 80 200 800]);

imagesc(1:nx1,1:nx2,f,'parent',AXES(1))
ytick = get(AXES(1),'Ytick');
xlabel(AXES(1),'Sample');ylabel(AXES(1),'Sample')
set(AXES,'ydir','normal','fontsize',15,'ytick',ytick,'ylim',[1 nx2])

style = hgexport('factorystyle'); 
style.Bounds = 'tight'; 
hgexport(gcf,'-clipboard',style,'applystyle',true);
print -dmeta -clipboard