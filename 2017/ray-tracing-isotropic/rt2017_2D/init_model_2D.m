function [ray,time,dist] = init_model_2D(sou,rec,Model)

nr = size(rec,1);
ray = cell(1,nr);
time = zeros(nr,1);
dist = zeros(nr,1);
nl = length(Model.code);
vel_code = [1:round(nl/2),round(nl/2):-1:1];
V = Model.vp(vel_code);
V = V(:);
horizon = [];
nh = length(Model.code);
for h = 1:length(Model.code)
    horizon = cat(1,horizon,Model.horizon(Model.code(h)));
end


for k = 1:nr
    x0 = repmat(sou,nh,1) + repmat(((rec(k,:) - sou)/(nh+1)),nh,1).*repmat((1:nh)',1,2);
    [xs,time(k)] = fminunc(@f_traveltime_2D,x0(:,1),Model.options,sou,rec(k,:),V,Model.Approx,horizon,Model.interface);
%     [xs,time(k)] = lsqnonlin(@f_traveltime_2D,x0(:,1),[],[],[],sou,rec(k,:),V,Model.Approx,horizon,Model.interface);
    xz = zeros(nh,2);
    for h = 1:nh
        xz(h,:) = point_approximation_2D(Model.Approx,xs(h,:),horizon(h));
    end
    XYZ = [sou;xz;rec(k,:)];
    l = circshift(XYZ,-1)-XYZ;
    l = sqrt(sum(l.^2,2));
    dist(k) = sum(l(:));
    ray(k) = {XYZ};
end

end