clear variables;close all;
fz = @(x,y) sin(.05*x)+cos(.05*y) + 20;

dx = 5;
dy = 5;
x0 = -100;
y0 = -50;
 
x = x0:dx:100;
y = y0:dx:100;

nx = length(x);
ny = length(y);

[X,Y] = ndgrid(x,y);
Z = fz(X,Y) + .1*randn(size(X));
zz = Z(:);

n_points = 2;
order = 2;
lambda = 100;

X2 = nan(nx,ny);
Y2 = nan(nx,ny);
Z2 = nan(nx,ny);

for jx = 1:nx-1
    for jy = 1:ny-1
        xc = x(jx) + sign(randn)*randn(1,1);
        yc = y(jy) + sign(randn)*randn(1,1);
        
        ix = (-n_points:n_points) + round((xc-x0)/dx);
        ix = ix(ix>0 & ix<nx);
        
        iy = (-n_points:n_points) + round((yc-y0)/dy);
        iy = iy(iy>0 & iy<ny);
        
        [iX,iY] = ndgrid(ix,iy);
        ixy = [iX(:),iY(:)];
        ind = (ixy(:,2)-1)*nx + ixy(:,1);
        
        zz = reshape(Z(ind),length(ix),length(iy));
        [xx,yy] = ndgrid(x0 + (ix-1)*dx, y0 + (iy-1)*dy);
        try
            Vq = interp2(xx',yy',zz',xc,yc);
        catch
            1
        end
        
        X2(jx,jy) = xc;
        Y2(jx,jy) = yc;
        Z2(jx,jy) = Vq;
    end
end
%%
Z3 = fz(X2,Y2);
mesh(X2,Y2,Z2,'facecolor','none','edgecolor','k');hold on;
mesh(X2,Y2,Z3,'facecolor','none','edgecolor','r');
