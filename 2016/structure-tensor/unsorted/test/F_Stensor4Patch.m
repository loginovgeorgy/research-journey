function [Stack,SPlane,lambda1,lambda2,lambda3,dX,dY,dT] = F_Stensor4Patch(f,nx,ny,nt,dt,xRecUV,sigma)

[xxn,yyn]=ndgrid(1:nx,1:ny);
nXnY = [reshape(xxn,[],1) reshape(yyn,[],1)];

[du,dv,dudx,dudy,dvdx,dvdy] = F_uv2xy(xRecUV,nx,ny);

% outs = [1 2 15 36 38];
outs = [];

f2 = f;
f2(:,outs) = nan;
f2 = reshape(f2,nt,nx,ny);

%%%%%% Calculate tensor through Gradient
[dfdu,dfdt,dfdv] = gradient(f2,du,dt,dv);
dfdx = dfdu*dudx + dfdv*dvdx;
dfdy = dfdu*dudy + dfdv*dvdy;


%%%%%% Get mean with nan exception
dfdx = reshape(dfdx,nt,[]);
dfdy = reshape(dfdy,nt,[]);
dfdt = reshape(dfdt,nt,[]);

exclude = unique([find(isnan(dfdx(1,:))) find(isnan(dfdy(1,:))) find(isnan(dfdt(1,:)))]);
dfdx(:,exclude) = [];
dfdy(:,exclude) = [];
dfdt(:,exclude) = [];

dfdx = sum(dfdx,2)/size(dfdx,2);
dfdy = sum(dfdy,2)/size(dfdy,2);
dfdt = sum(dfdt,2)/size(dfdt,2);


% %%%%%% Get mean through dx,dy
% dfdx = mean(reshape(dfdx,nt,[]),2);
% dfdy = mean(reshape(dfdy,nt,[]),2);
% dfdt = mean(reshape(dfdt,nt,[]),2);

%%%%%% Build structure tensor
T = [(dfdx.*dfdx) (dfdy.*dfdy) (dfdt.*dfdt) (dfdt.*dfdy) (dfdx.*dfdt) (dfdx.*dfdy)];

%%%%%% Smooth structure tensor in time
T = F_GaussSmoothing1D(T,sigma);

Stack = zeros(nt,1); 
lambda1 = zeros(nt,1);
lambda2 = zeros(nt,1);
lambda3 = zeros(nt,1);
dX = zeros(nt,1);
dY = zeros(nt,1);
dT = zeros(nt,1);
SPlane = zeros(nt,nx*ny);

f(:,outs) = 2*eps;
f = reshape(f,[],1);
% disp('>>> "Structure Tensor" in running ...')
for jt = 1:nt
    
    tmpm = [
        T(jt,1) T(jt,6) T(jt,5);...
        T(jt,6) T(jt,2) T(jt,4);...
        T(jt,5) T(jt,4) T(jt,3)];
    
%     [vec,val] = eig(tmpm);
    [~,val,vec] = svd(tmpm);
    
    [~,ind] = max([val(1,1) val(2,2) val(3,3)]);
    val = sort([val(1,1); val(2,2); val(3,3)],'descend');
%     if vec(3,ind)<0
%         vec(1:3,ind) = -vec(1:3,ind);
%     end
    
    t = -vec(1,ind)*(xRecUV(:,1)-mean(xRecUV(:,1)))/vec(3,ind)...
        - vec(2,ind)*(xRecUV(:,2)-mean(xRecUV(:,2)))/vec(3,ind);
    
    rows = round(t/dt) + jt;
    ind1 = find(rows>0 & rows<nt);
    rows = rows(ind1);
    cols = nXnY(ind1,1);
    slic = nXnY(ind1,2);
    
    indexes = (slic-1)*nx*nt + (cols-1)*nt + rows;
    
    % % %     fill the outputs
    Stack(jt) = sum(f(indexes));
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