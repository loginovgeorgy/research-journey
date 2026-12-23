function [TracesOut,R,w] = FiltSignal(TracesIn,dt,b)

ns = size(TracesIn,1);
if any(diff(b))<0
    disp('Wrong Filter boarders');
    return;
end
do = 1/((ns-1)*dt);
nw = floor(ns/2)+1;

bj = round(b/do)+1;
bj(bj>nw) = nw;
bj(bj<1) = 1;

Filter = zeros(nw,1);
Filter(bj(2):bj(3)) = 1;
Filter(bj(1):bj(2)) = linspace(0,1,length(bj(1):bj(2)));
Filter(bj(3):bj(4)) = linspace(1,0,length(bj(3):bj(4)));

Filter = Filter(:);
FilterFull = [Filter(end:-1:1);Filter(2:end-(mod(ns,2)==0))];

Z = fftshift(fft(ifftshift(TracesIn)));
R = abs(Z(1:nw,:));
R = R(end:-1:1,:);
w = linspace(0,1/2/dt,nw);

Z = abs(Z).*repmat(FilterFull,1,size(TracesIn,2)).*exp(1i*angle(Z));
TracesOut = real(ifftshift(ifft(ifftshift(Z))));
end % of function F_FilterBuild