function YData = Signal_Berlage(t,p)
a0 = p(1);
f = p(2);
tau = p(3);
alpha = p(4);
YData = a0*(t-tau).*exp(-alpha.*(t-tau).^2).*sin(2*f*pi*(t-tau));
YData(t<p(3)) = 0;
end