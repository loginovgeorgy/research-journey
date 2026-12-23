function U = OpenST_LSM3D_EXTERNAL(V,SRC,varargin)

if nargin > 2
    H = varargin{1};
else
    H = [1, 1, 1];
end;

if nargin > 3
    EPS = varargin{2};
else
    EPS = 0.01 * min(H(:)) / max(V(:));
end;

if nargin > 4
    MAX_ITER = varargin{3};
else
    MAX_ITER = 100;
end;

V = permute(V,[3 2 1]);
hdf5write('input.h5','/V',V)
hdf5write('input.h5','/HI',H(1),'WriteMode','append')
hdf5write('input.h5','/HJ',H(2),'WriteMode','append')
hdf5write('input.h5','/HK',H(3),'WriteMode','append')

cmdstr = sprintf('EIKONAL_HDF5.exe input.h5 output.h5 %.20e %.20e %.20e V %.20e %i',...
    SRC(1),SRC(2),SRC(3),EPS,MAX_ITER);
fprintf('Command: "%s"\n',cmdstr);
system(cmdstr);

U = hdf5read('output.h5','/T');
U = permute(U,[3 2 1]);

delete input.h5
delete output.h5

end
