function val = get_max_amplitude(a, interval)

amplitude = a(interval, :);
abs_amplitude = abs(amplitude);
sign_amplitude = sign(amplitude);
sign_amplitude = sign_amplitude(:);
ij = 0:size(amplitude,1):((size(amplitude,2) - 1)*size(amplitude,1));
[val, ind] = max(abs_amplitude);
val = val(:).*sign_amplitude(ij + ind);


end