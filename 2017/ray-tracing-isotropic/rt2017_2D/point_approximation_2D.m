function [xyz,dzdx] = point_approximation_2D(Approx,xy,horizon)


deps_x = Approx.deps_x;
n_points = Approx.n_points;
order = Approx.order;
lambda = Approx.lambda;

switch Approx.type
    case 'normalEq'
        dx = horizon.dx;
        x0 = horizon.x0;
        nx = horizon.nx;
        
        Z = horizon.Z(:);
        
        xc = xy(1);
        ix = (-n_points:n_points) + round((xc-x0)/dx);
        ix = ix(ix>0 & ix<nx);
        
        px = reshape(x0+(ix-1)*dx,[],1);
        pz = reshape(Z(ix),[],1);
        
        px = polynom(px,order);
        
        reg = lambda*eye(size(px,2),size(px,2));
        reg(1,1) = 0;
        thetta = pinv(px'*px + reg)*px'*pz;
        
        x2 = [xc;xc+deps_x];
        dzdx = diff(polynom(x2,order)*thetta)/deps_x;
        z = polynom(xc,order)*thetta;
%         dzdx = polynom_diff(xc+deps_x,order,thetta);
    case 'interp2'
        dx = Model.dx;
        dy = Model.dy;
        x0 = Model.x0;
        y0 = Model.y0;
        nx = Model.nx;
        ny = Model.ny;
        Z = Model.Z(:);
        
        xc = xy(1);
        yc = xy(2);
        
        ix = (-n_points:n_points) + round((xc-x0)/dx);
        ix = ix(ix>0 & ix<nx);
        
        iy = (-n_points:n_points) + round((yc-y0)/dy);
        iy = iy(iy>0 & iy<ny);
        
        [iX,iY] = ndgrid(ix,iy);
        ixy = [iX(:),iY(:)];
        ix = (ixy(:,2)-1)*nx + ixy(:,1);
        
        zz = reshape(Z(ix),length(ix),length(iy));
        [xx,yy] = ndgrid(x0 + (ix-1)*dx, y0 + (iy-1)*dy);
        try
            z = interp2(xx',yy',zz',xc,yc,'spline');
        catch
            1
        end
    case 'scatteredInterpolant'
        z = Model.F(xy(1),xy(2));
end
xyz = [xy,z];

end