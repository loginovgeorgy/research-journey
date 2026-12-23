function moveout = moveout_correction(traces, time_int)
moveout = zeros(size(traces));
for r = 1:size(traces,2)
    moveout(:, r) = circshift(traces(:,r), -time_int(r));
end
end