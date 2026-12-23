function [p,L,p0] = M_getTheP(Data,t)
if isrow(Data)
    Data=Data';
end

Es=abs(hilbert(Data));

p0 = zeros(4,1);
[p0(1),p0(4)] = max(Es); % starting guess amplitude and time shift

% find first index that is above threshold, i.e. starting point of
% interval I
firstI = find(Es(1:p0(4))<(abs(p0(1))*eps),1,'last')+1;
if isempty(firstI)
    firstI = 1;
end
if any(diff(Es(firstI:p0(4))))<-eps
    firstI = firstI+find(diff(Es(firstI:p0(4)))<-eps,1,'last');
end
% find last index
lastI = find(Es(p0(4):end)<(abs(p0(1))*eps),1,'first')+p0(4)-2;
if isempty(lastI)
    lastI = length(Es);
end
if any(diff(Es(p0(4):lastI))>eps)
    lastI = p0(4)-1+find(diff(Es(p0(4):lastI))>eps,1,'first');
end
% left decay approximate
ts = (firstI:(p0(4)-1)).';
if isempty(ts)
    lD = 0;
else
    lD = median(log(abs(p0(1))./Es(ts))./((ts-p0(4)).^2));
end
% right decay approximate
ts = ((p0(4)+1):lastI).';
if isempty(ts)
    rD = 0;
else
    rD = median(log(abs(p0(1))./Es(ts))./((ts-p0(4)).^2));
end
p0(2) = (lD+rD)/2;
p0(3) = (lD-rD)/(lD+rD);
if isnan(p0(3))
    p0(3) = 0;
end
p0(4)=t(p0(4));
% optimize parameters
E0=F_Envelope(t,p0);
relI = (abs(E0))>0.2;
% [p,fval] = fminsearch(@(p) C_Lval(res(relI),A(relI)),p0);
[p,L] = fminsearch(@(p) C_Lval(p,Es,t,relI),p0,optimset('Display','off'));
end

