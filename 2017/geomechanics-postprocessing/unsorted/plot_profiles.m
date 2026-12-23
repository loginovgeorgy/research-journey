clear variables;
% close all;
path = 'data';
files = struct2cell(dir(fullfile(path, '*.mat')))';
files = fullfile(path, files(:,1));
% files = files(5:end);
% shift = [100, 100 ];
shift = 0;
K = 5;
for k = 1: length(files);
model  = load(files{k});
model = model.Model;
amp = nanmax(abs([model.x(:); model.y(:)]));
figure;
ind = 0;
v1 = [];
v2 = [];
for j = 1:5:size(model.x, 2)
    ux = model.x(:, j);
    uy = model.y(:, j);
    data = [ux(:), uy(:)];
    ampc = nanmax(abs([ux(:);uy(:)]));
%     ux = ux/(amp + 2*eps);
%     uy = uy/(amp + 2*eps);
    pk = find(diff(abs(ux)/ampc + abs(uy)/ampc)>.0001,1,'first');
    
    [u,s,d] = svds(data(pk:end,:));
    data = (d*data')';
    
    if dot(d(:,1), [0,1]) < 0
       d = -d ;
    end
%     data = data*d;
    v1 = cat(2, v1, d(:,1));
    v2 = cat(2, v2, d(:,2));
    ux = data(:,1);
    uy = data(:,2);
    

    ux = ux/(amp + 2*eps);
    uy = uy/(amp + 2*eps);
    
    plot(ind + K*ux, 'k');hold on;
    plot(pk*[1,1]+shift, ind + [-.5, .5], 'b');hold on;
    plot(ind + K*uy, 'r');hold on;
    ind = ind + 1;
end
[~, name] = fileparts(files{k});
% title([num2str(k),'_____', name], 'interpreter', 'none')
% C = getframe(gcf);
% imwrite(C.cdata,fullfile(path,[name '.png']));
% close all;
end