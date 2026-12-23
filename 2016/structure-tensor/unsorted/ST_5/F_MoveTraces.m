function moveout = F_MoveTraces(data,shift)

moveout = zeros(size(data));
for k = 1:size(data,2)
    tr2_2 = circshift(data(:,k),-shift(k));
    if shift(k)>0
        tr2_2(end-shift(k)+1:end)=0;
    elseif(shift(k)<0)
        tr2_2(1:abs(shift(k)))=0;
    end
    moveout(:,k) = tr2_2;
end