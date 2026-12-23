function eigAng = s_tensor(f,dx1,dx2)

[nx1,nx2] = size(f);
[dfdx1,dfdx2] = gradient(f,dx1,dx2);

dfdx1 = sum(dfdx1,2)/size(dfdx1,2);
dfdx2 = sum(dfdx2,2)/size(dfdx2,2);

windowSize = 50;
b = (1/windowSize)*ones(1,windowSize);

T1(:,1) = (dfdx1(:).*dfdx1(:));
T1(:,2) = (dfdx2(:).*dfdx2(:));
T1(:,3) = (dfdx1(:).*dfdx2(:));
T1(:,4) = (dfdx2(:).*dfdx1(:));
T1 = filter(b,1,T1);
eigVal = zeros(nx1,1);
eigVec = zeros(nx1,2);
eigAng = zeros(nx1,1);
for k = 1:length(T1)
    [U,S,V] = svd([T1(k,1) T1(k,3);T1(k,4) T1(k,2)]);
    [tmpS,index] = sort(diag(S),'descend');
    V = V(:,index);
    eigVal(k) = max(abs(S(:)));
    
    eigVec(k,:) = V(:,index(1))';
    if eigVec(k,2)<0
            eigVec(k,:) = -eigVec(k,:);
    end
        
    eigAng(k) = acos(dot([eigVec(k,:)],[0 1]))*180/pi;
% eigAng(k) = atan2(eigVec(k,2),eigVec(k,1))*180/pi;
end