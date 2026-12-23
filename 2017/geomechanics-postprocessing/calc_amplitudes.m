function [UXp, UYp, UXs, UYs]  = calc_amplitudes(Source, Receiver, m, kp)
nRec = size(Receiver,1);

m = [m(1), m(3); m(3), m(2)];
n = (Receiver-repmat(Source(:)', nRec, 1));
R = sqrt(sum(n.^2, 2));
n = n./repmat(R(:), 1,2);
np = diag(n * m * n');
UXp = (n(:,1)./R).* np / (kp^3);
UYp = (n(:,2)./R).* np / (kp^3);


nx = -repmat(n(:,1), 1, 2).*n;
nx(:,1) = nx(:,1) + 1;

ny = - repmat(n(:,2), 1, 2).*n;
ny(:,2) = ny(:,2) + 1;

UXs = diag(nx * m * n')./(R * 1);
UYs = diag(ny * m * n')./(R * 1);

            
end
