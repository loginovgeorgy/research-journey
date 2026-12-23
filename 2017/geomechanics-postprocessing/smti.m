function mti = smti(A, y, varargin)
if length(nargin) > 2
    ld = varargin{1};
else
    ld = 0;
end
is_not_nan = ~any(isnan(y),2);
y = y(is_not_nan,:);
A = A(is_not_nan, :);
B = A'*A;
E = ld*eye(size(B));
E(1,1) = 0;
mti = pinv(A'*A + E)*(A')*y;