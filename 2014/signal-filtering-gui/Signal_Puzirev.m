function YData = Signal_Puzirev(t,p)

a0 = p(1);
f = p(2);
tau = p(3);
alpha = p(4);
thetta = p(5);

YData = a0*exp(-(alpha^2).*(t-tau).^2).*sin(2*pi*f.*(t-tau)+thetta);
end