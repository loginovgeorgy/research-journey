function s = moving_average(s, w)
s = filter(ones(1, w)/w, 1 , s);
end