function FilterFull = FilterBuild(FilterType,FilterParameters,dt,Ns)

nw = Ns/2;add = [];
if mod(Ns,2) ~= 0;nw = (floor(Ns/2));add = 0;end

T = (Ns-1)*dt;
dw = 1/T;
xfpI = round(FilterParameters/dw)+1;

FilterHalf = zeros(1,nw);

switch FilterType
    case 'BandPass'
        FilterHalf(xfpI(1):xfpI(2)) = linspace(0,1,length(xfpI(1):xfpI(2)));
        FilterHalf(xfpI(2):xfpI(3)) = 1;
        FilterHalf(xfpI(3):xfpI(4)) = linspace(1,0,length(xfpI(3):xfpI(4)));
        FilterFull = [fliplr(FilterHalf) add FilterHalf];
        
    case 'LowPass'
        FilterHalf(1:xfpI(1)) = 1;
        FilterHalf(xfpI(1):xfpI(2)) = linspace(1,0,length(xfpI(1):xfpI(2)));
        FilterFull = [fliplr(FilterHalf) add FilterHalf];
        
    case 'HighPass'
        FilterHalf(xfpI(1):xfpI(2)) = linspace(0,1,length(xfpI(1):xfpI(2)));
        FilterHalf(xfpI(2):end) = 1;
        FilterFull = [fliplr(FilterHalf) add FilterHalf];
end
end