function TravelTime = simpletime(xyz,sou,rec,vp)

l1 = sqrt(sum((sou - xyz).^2));
l2 = sqrt(sum((rec - xyz).^2));
TravelTime = (l1+l2)/vp;

end
