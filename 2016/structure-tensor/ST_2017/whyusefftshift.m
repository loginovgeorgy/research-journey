close all;
Bx = 50; 
A = sqrt(log(2))/(2*pi*Bx); 
fs = 500; %sampling frequency 
dt = 1/fs; %time step 
T=1; %total time window 
t = -T/2:dt:T/2; %time grids 
df = 1/T; %freq step 
Fmax = 1/2/dt; %freq window 
f=-Fmax:df:Fmax; %freq grids, not used in our examples, could be used by plot(f, X)
x = exp(-t.^2/(2*A^2)); 
Xan = A*sqrt(2*pi)*exp(-2*pi^2*f.^2*A^2); %X(f), analytical Fourier transform of x(t), real 
Xfft = dt * fft(x); %directly using fft() 
Xfftshift = dt * fft(fftshift(x)); %using fftshift() before fft() 
Xfinal = dt * fftshift(fft(ifftshift(x))); %identical with analytical X(f), also note dt 
subplot(211); plot(f,Xan,f,real(Xfinal),'--'); 
subplot(212); plot(f,imag(Xfinal));
%%
close all; clear all;

% dt is to scale the amplitude of X equal to its analytical Fourier transform X(f)

Bx = 10;
A = sqrt(log(2))/(2*pi*Bx);
fs = 500; %sampling frequency
dt = 1/fs; %time step
T=1; %total time window
t = -T/2:dt:T/2-dt; %time grids
df = 1/T; %freq step
Fmax = 1/2/dt; %freq window
f=-Fmax:df:Fmax-df; %freq grids, not used in our examples, could be used by plot(f, X)

x = exp(-t.^2/2/A^2);
Xan = A*sqrt(2*pi)*exp(-2*pi^2*f.^2*A^2); %X(f), analytical Fourier transform of x(t), real
Xfft = dt * fft(x); %directly using fft()
Xfftshift = dt * fft(fftshift(x)); %using fftshift() before fft()
Xfinal = dt * fftshift(fft(ifftshift(x))); %identical with analytical X(f), also note dt

plot(f,imag(Xan));hold on;
plot(f,imag(Xfft));hold on;
plot(f,imag(Xfinal));hold on;