function UZp = vvp_amplitudes(Source,Receiver,m)
m = moment_convert(m);
nRec = size(Receiver,1);
Dim = 1;

switch length(m(:))
    case 6
        m = moment_convert(m);
    case 9
        
    otherwise
        UZp = nan(nRec,Dim);
        return
end
n = (Receiver-repmat(Source(:)', nRec, 1));
R = sqrt(sum(n.^2, 2));
n = n./repmat(R(:), 1,3);
n2 = diag(n * m * n');
UZp = (n(:,3)./R).* n2;
end
