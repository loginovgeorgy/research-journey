function [dfdu,dfdt,dfdv] = F_getGradient(f,du,dt,dv)
nu = size(f,2);
nv = size(f,3);

dfdu(:,1,:) = (f(:,2,:)-f(:,1,:))/du;
dfdu(:,nu,:) = (f(:,end,:)-f(:,end-1,:))/du;
dfdu(:,2:nu-1,:) = (f(:,3:end,:)-f(:,1:end-2,:))/du;

dfdv = (f(:,:,2:end)-f(:,:,1:end-1))/dv;
dfdt = (f(2:end,:,:)-f(1:end-1,:,:))/dt;

dfdu = dfdu(:,1:nu-1,1:nv-1);
dfdv = dfdv(:,1:nu-1,1:nv-1);
dfdt = dfdt(:,1:nu-1,1:nv-1);
dfdt(end+1,:,:) = 0;
end