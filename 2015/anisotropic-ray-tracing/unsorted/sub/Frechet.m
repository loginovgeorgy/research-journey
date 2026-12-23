function temp=Frechet(Model,t0)
RayR=Model.Ray4Frechet(:,1:3);
Vsourse=Model.Ray4Frechet(:,4);
LRayR=sqrt(sum(RayR(:,1:3).^2,2)).*Vsourse;
% temp=sum((2*(RayR.*repmat(t0-Model.Time(:),1,3)))./repmat(LRayR,1,3));

temp=sum(((2*RayR.*repmat(t0-Model.Time(:),1,3)))./repmat(LRayR,1,3));
% temp=sum((RayR)./repmat(LRayR,1,3));
% temp=(((X-Xs)+A*(Z-Zs))/(l1*V1))-(((Xr-X)+A*(Zr-Z))/(l2*V2));
end