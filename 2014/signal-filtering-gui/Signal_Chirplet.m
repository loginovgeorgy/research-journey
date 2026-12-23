function YData = Signal_Chirplet(t,p)
K=4;
a0 = p(1);
f = p(2)*2*pi;
tau = p(3);
alpha = p(4);
thetta = p(5);
betta = p(6);
gamma = p(7);

E=a0*exp(-alpha*(1-betta*tanh( K*(t-tau) )).*((t-tau).^2));
F=cos(f*(t-tau)+gamma*(t-tau).^2+thetta);
YData = E.*F;

end