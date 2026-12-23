function [ray,time] = init_model(sou,rec,Model)

nr = size(rec,1);
ray = cell(1,nr);
time = zeros(nr,1);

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
    x0 = repmat(sou,nh,1) + repmat(((rec(k,:) - sou)/(nh+1)),nh,1).*repmat((1:nh)',1,3);
    [xs,time(k)] = fminunc(@f_traveltime,x0(:,1:2),Model.options,sou,rec(k,:),V,Model.Approx,horizon);
    xyz = zeros(nh,3);
    for h = 1:nh
        xyz(h,:) = point_approximation(Model.Approx,xs(h,:),horizon(h));
    end
    ray(k) = {[sou;xyz;rec(k,:)]};
end

end