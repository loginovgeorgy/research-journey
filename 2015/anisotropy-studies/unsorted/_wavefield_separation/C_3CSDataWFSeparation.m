%%% 3-Component Seismic data wavewield separation 
%%% The script produces rotation of a 3C trace to separate waves to the
%%% components
%%%
%%% ....
function traceOut = C_3CSDataWFSeparation(traceIn)

X = traceIn(:,1);
Y = traceIn(:,2);
Z = traceIn(:,3);



% u12 = corrcoef(X,Y);
% u13 = corrcoef(X,Z);
% u23 = corrcoef(Y,Z);
% u12 = u12(1,2);
% u13 = u13(1,2);
% u23 = u23(1,2);

u11 = mean( (X-mean(X)).*(X-mean(X)) );
u22 = mean( (Y-mean(Y)).*(Y-mean(Y)) );
u33 = mean( (Z-mean(Z)).*(Z-mean(Z)) );
u12 = mean( (X-mean(X)).*(Y-mean(Y)) );
u13 = mean( (X-mean(X)).*(Z-mean(Z)) );
u23 = mean( (Z-mean(Z)).*(Y-mean(Y)) );
% 
U = [...
    u11 u12 u13;...
    u12 u22 u23;...
    u13 u23 u33];




% u11 = cov(X,X);u12 = cov(X,Y);u13 = cov(X,Z);
% u21 = cov(Y,X);u22 = cov(Y,Y);u23 = cov(Y,Z);
% u31 = cov(Z,X);u32 = cov(Z,Y);u33 = cov(Z,Z);

% % u11 = max((u11(:)));
% % u12 = min((u12(:)));
% % u13 = min((u13(:)));
% % u21 = min((u21(:)));
% % u22 = max((u22(:)));
% % u23 = min((u23(:)));
% % u31 = min((u31(:)));
% % u32 = min((u32(:)));
% % u33 = max((u33(:)));

% u11 = u11(1,2);
% u12 = u12(1,2);
% u13 = u13(1,2);
% u21 = u21(1,2);
% u22 = u22(1,2);
% u23 = u23(1,2);
% u31 = u31(1,2);
% u32 = u32(1,2);
% u33 = u33(1,2);
% U = [...
%     u11(1) u12(1) u13(1);...
%     u21(1) u22(1) u23(1);...
%     u31(1) u32(1) u33(1);
%     ];


        
% [~,val,vec] = svd(U);
[vec,val] = eig(U);
val = diag(val).^2;
val = val/max(val);
[~,eigIdx] = sort(val,'descend');
vec = vec(:,eigIdx);

% vector3 = cross(vec(:,1), vec(:,2));
%         dotprod = dot(vector3, vec(:,3));
%         if dotprod<0
%             vec(:,3) = -vec(:,3);
%         end
traceOut = traceIn*(vec');
% traceOut = traceIn*(vec);

end
