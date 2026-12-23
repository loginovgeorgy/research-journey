function ang=MyArTan(y,x)
%% ArcTangens Function
ang=atan(y/x);
if (x>0&&y>=0)

elseif(x>0&&y<0)
    ang=ang+2*pi;
elseif(x<0)
    ang=ang+pi;
elseif(x==0&&y>0)
    ang=pi/2;
elseif(x==0&&y<0)
    ang=3*pi/2;
elseif(x==0&&y==0)
    ang=nan;
end
end