function [FilterHalf,FilterFull] = FilterCalculate()

FilterType = PropertiesGet('FilterType');
FilterParameters = PropertiesGet('FilterParameters');
nw = PropertiesGet('nw');
dw = PropertiesGet('dw');


xfpI = round(FilterParameters/dw)+1;
add = [];
if mod(nw,2) ~= 0;add = 0;end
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

% PropertiesSet('FilterFull',FilterFull);
end % of function BuildFilter