function [p,firstI,lastI] = SignalEnvelope(Data,epsS)
Data = reshape(Data,[],1);
p = zeros(4,1);
[p(1),p(4)] = max(Data); % starting guess amplitude and time shift

% find first index that is above threshold, i.e. starting point of
% interval I
firstI = find(Data(1:p(4))<(abs(p(1))*epsS),1,'last')+1;
if isempty(firstI)
    firstI = 1;
end
if any(diff(Data(firstI:p(4))))<-epsS
    firstI = firstI+find(diff(Data(firstI:p(4)))<-epsS,1,'last');
end

% find last index
lastI = find(Data(p(4):end)<(abs(p(1))*epsS),1,'first')+p(4)-2;
if isempty(lastI)
    lastI = length(Data);
end
if any(diff(Data(p(4):lastI))>epsS)
    lastI = p(4)-1+find(diff(Data(p(4):lastI))>epsS,1,'first');
end
I = (firstI:lastI).';

% left decay approximate
ts = (firstI:(p(4)-1)).';
if isempty(ts)
    lD = 0;
else
    lD = median(log(abs(p(1))./Data(ts))./((ts-p(4)).^2));
end

% right decay approximate
ts = ((p(4)+1):lastI).';
if isempty(ts)
    rD = 0;
else
    rD = median(log(abs(p(1))./Data(ts))./((ts-p(4)).^2));
end

p(2) = (lD+rD)/2;
p(3) = (lD-rD)/(lD+rD);
if isnan(p(3))
    p(3) = 0;
end
end