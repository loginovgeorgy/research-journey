function YData = SignalSynthetic(t,p,Type)

switch Type
    case 'Berlage'
        a0 = p(1);
        f = p(2);
        tau = p(3);
        alpha = p(4);
        
        YData = a0*(t-tau).*exp(-alpha.*(t-tau).^2).*sin(2*f*pi*(t-tau));
        YData(t<p(3)) = 0;
        
    case 'Chirplet'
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
        
    case 'Puzirev'
        a0 = p(1);
        f = p(2);
        tau = p(3);
        alpha = p(4);
        thetta = p(5);
        
        YData = a0*exp(-(alpha^2).*(t-tau).^2).*sin(2*pi*f.*(t-tau)+thetta);
        
    case 'Ricker'
        a0 = p(1);
        f = p(2);
        tau = p(3);
        
        YData = a0*(1-2*pi*pi*f*f*(t-tau).^2).*exp(-pi*pi*f*f*(t-tau).^2);
end
end