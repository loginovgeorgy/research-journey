function [Stack,SPlane,lambda1,lambda2,lambda3,dX,dY,dT,Stack2] = F_Stensor4Patch(f,nx,ny,nt,dt,xRecUV,sigma)

[xxn,yyn]=ndgrid(1:nx,1:ny);
nXnY = [reshape(xxn,[],1) reshape(yyn,[],1)];

[du,dv,dudx,dudy,dvdx,dvdy,xRecXY,AV,dx,dy] = F_uv2xy(xRecUV,nx,ny);

f = reshape(f,nt,nx,ny);

%%%%%% Calculate tensor through Gradient
% [dfdu,dfdt,dfdv] = gradient(f,du,dt,dv);
% dfdx = dfdu*dudx + dfdv*dvdx;
% dfdy = dfdu*dudy + dfdv*dvdy;
[dfdx,dfdt,dfdy] = gradient(f,dx,dt,dy);
%%%%%% Get mean through dx,dy
dfdx = mean(reshape(dfdx,nt,[]),2);
dfdy = mean(reshape(dfdy,nt,[]),2);
dfdt = mean(reshape(dfdt,nt,[]),2);

%%%%%% Build structure tensor
T = [(dfdx.*dfdx) (dfdy.*dfdy) (dfdt.*dfdt) (dfdt.*dfdy) (dfdx.*dfdt) (dfdx.*dfdy)];

%%%%%% Smooth structure tensor in time
T = F_GaussSmoothing1D(T,sigma);
dfdx = F_GaussSmoothing1D(dfdx,sigma);
dfdy = F_GaussSmoothing1D(dfdy,sigma);
dfdt = F_GaussSmoothing1D(dfdt,sigma);
Stack = zeros(nt,1); Stack2 = zeros(nt,1); 
lambda1 = zeros(nt,1);
lambda2 = zeros(nt,1);
lambda3 = zeros(nt,1);
dX = zeros(nt,1);
dY = zeros(nt,1);
dT = zeros(nt,1);
SPlane = zeros(nt,nx*ny);

f = reshape(f,[],1);
% disp('>>> "Structure Tensor" in running ...')
for jt = 1:nt
    
    tmpm = [
        T(jt,1) T(jt,6) T(jt,5);...
        T(jt,6) T(jt,2) T(jt,4);...
        T(jt,5) T(jt,4) T(jt,3)];
    
%     [vec,val] = eig(tmpm);
    [~,val,vec] = svd(tmpm);
%     
    [~,ind] = max([val(1,1) val(2,2) val(3,3)]);
    val = sort([val(1,1); val(2,2); val(3,3)],'descend');
%     vec = [dfdx(jt); dfdy(jt); dfdt(jt)];ind=1;
%     val = [3 2 1];
%     if vec(3,ind)<0
%         vec(1:3,ind) = -vec(1:3,ind);
%     end
%     t = -vec(1,ind)*(xRecUV(:,1)-mean(xRecUV(:,1)))/vec(3,ind)...
%         - vec(2,ind)*(xRecUV(:,2)-mean(xRecUV(:,2)))/vec(3,ind);
    t = -vec(1,ind)*(xRecXY(:,1)-mean(xRecXY(:,1)))/vec(3,ind)...
        - vec(2,ind)*(xRecXY(:,2)-mean(xRecXY(:,2)))/vec(3,ind);
    
    Px_xy = (-vec(1,ind)./vec(3,ind));
    Py_xy = (-vec(2,ind)./vec(3,ind));
    velxy = 1./sqrt(Px_xy.^2 + Py_xy.^2);
    
    
    rows = round(t/dt) + jt;
    ind1 = find(rows>0 & rows<nt);
    rows = rows(ind1);
    cols = nXnY(ind1,1);
    slic = nXnY(ind1,2);
    
    indexes = (slic-1)*nx*nt + (cols-1)*nt + rows;
    
    % % %     fill the outputs

    Stack(jt) = sum(f(indexes));
    if velxy>=3100
        Stack2(jt) = sum(f(indexes));
    end
    
    SPlane(jt,:) = t;
    dX(jt) = vec(1,ind);
    dY(jt) = vec(2,ind);
    dT(jt) = vec(3,ind);
    lambda1(jt) = val(1);
    lambda2(jt) = val(2);
    lambda3(jt) = val(3);
    
end
% disp('>>> "Structure Tensor" finished')
end