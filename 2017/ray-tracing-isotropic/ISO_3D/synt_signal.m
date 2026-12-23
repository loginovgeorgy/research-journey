function [s,f0] = synt_signal(dt, ns, t0)

t = (0:(ns-1))*dt;
fn = 1/2/dt;

f01 = fn/10;f02 = fn/10;
g01 = fn/dt/100;g02 = fn/dt/100;
f0 = (f02-f01).*rand + f01;
g0 = (g02-g01).*rand + g01;

s = (t-t0).*exp(-g0.*(t-t0).^2).*sin(2*f0*pi*(t-t0));
s(t<t0) = 0;
s = s/max(abs(s(:)));