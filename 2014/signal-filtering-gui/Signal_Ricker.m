function YData = Signal_Ricker(t,p)
a0 = p(1);
f = p(2);
tau = p(3);
YData = a0*(1-2*pi*pi*f*f*(t-tau).^2).*exp(-pi*pi*f*f*(t-tau).^2);
end