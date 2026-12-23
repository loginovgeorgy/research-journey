function [xyz,dzdx,dzdy] = point_approximation(Approx,xy,horizon)

deps_x = Approx.deps_x;
deps_y = Approx.deps_y;
n_points = Approx.n_points;
order = Approx.order;
lambda = Approx.lambda;

switch Approx.type
    case 'scatteredInterpolant'
        z = Model.F(xy(1),xy(2));
        
    case 'normalEq'
        dx = horizon.dx;
        dy = horizon.dy;
        x0 = horizon.x0;
        y0 = horizon.y0;
        nx = horizon.nx;
        ny = horizon.ny;
        Z = horizon.Z(:);
        
        xc = xy(1);
        yc = xy(2);
        ix = (-n_points:n_points) + round((xc-x0)/dx);
        ix = ix(ix>0 & ix<nx);
        
        iy = (-n_points:n_points) + round((yc-y0)/dy);
        iy = iy(iy>0 & iy<ny);
        
        [iX,iY] = ndgrid(ix,iy);
        ixy = [iX(:),iY(:)];
        ind = (ixy(:,2)-1)*nx + ixy(:,1);
        
        px = (ixy(:,1)-1)*dx + x0;
        py = (ixy(:,2)-1)*dy + y0;
        pz = reshape(Z(ind),[],1);
        
        pxy = polynom([px py],order);
        reg = lambda*eye(size(pxy,2),size(pxy,2));
        reg(1,1) = 0;
        thetta = pinv(pxy'*pxy + reg)*pxy'*pz;
        z = polynom([xc yc],order)*thetta;

        dzdx = diff(polynom([xc-deps_x yc;xc+deps_x yc],order)*thetta)/deps_x/2;
        dzdy = diff(polynom([xc yc-deps_y;xc yc+deps_y],order)*thetta)/deps_y/2;
        
    case 'interp2'
        dx = horizon.dx;
        dy = horizon.dy;
        x0 = horizon.x0;
        y0 = horizon.y0;
        nx = horizon.nx;
        ny = horizon.ny;
        Z = horizon.Z(:);
        
        xc = xy(1);
        yc = xy(2);
        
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
        z = interp2(xx',yy',zz',xc,yc,'spline');
        catch
            1
        end
end
xyz = [xy,z];

end