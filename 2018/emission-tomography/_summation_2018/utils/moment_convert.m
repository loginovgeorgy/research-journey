function m = moment_convert(m)
switch length(m(:))
    case 6
        m = [m(1), m(6), m(5);
            m(6), m(2), m(4);
            m(5), m(4), m(3)];
    case 9
        m = [m(1,1), m(2,2), m(3,3), m(2,3), m(1,3), m(1,2)];
    otherwise
        return
        
end

end