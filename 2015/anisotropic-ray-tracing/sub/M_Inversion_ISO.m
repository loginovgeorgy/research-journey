function F=M_Inversion_ISO(Sou0,Reciever,TimeObs)

TimeSyn = F_Rays_Properties_ISO(Reciever,Sou0);
F=sqrt(sum(((TimeObs-TimeSyn).^2)));

end