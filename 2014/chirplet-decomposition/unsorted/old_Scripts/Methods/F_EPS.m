function D_H=F_EPS(S,nl)

H=zeros(length(S),1);
for k=nl:length(S)-nl
    tmp=zeros(nl,1);
    for j=1:nl
        tmp(j)=std(S((k-nl:k)+j));
    end
    [~,iss]=min(tmp);
    H(k)=mean(S((k-nl:k)+iss));
end

D_H=abs(diff(H));
D_H([1:nl,end-nl:end])=0;