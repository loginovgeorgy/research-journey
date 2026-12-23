function temp = M_hyperbola(vec,xyz,f0,dt)


fm = hyperbola(xyz,vec);
fm = ((fm - min(fm))/dt);
% fm = ((fm)/dt);
f0 = f0-min(f0);
% fm = detrend(fm,'constant');
% f0 = detrend(f0,'constant');
temp = (sum((fm(:)-f0(:)).^2));

% disp([temp vec])