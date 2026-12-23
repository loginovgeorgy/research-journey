function main
data = load('dat_07.mat');
data = data.Data(400:750,:);
ind = load('static');
ind = ind.ind;
imagesc(data, 'ButtonDownFcn', @callback);
hold on;
h = plot(1:360,ind, 'k', 'tag', 'sadasfd');
for i=1:36:360
    plot(i*[1 1], [1 size(data,1)], 'k')
end
    function callback(varargin)
        cp = get(gca,'currentpoint');
        x = round(cp(1,1));
        y = round(cp(1,2));
        interv = (-10:10);
        [~, yy] = max((data(interv + y, x)));
        ind(x) = y + interv(yy);
        set(h, 'ydata', ind);
        save('static', 'ind')
    end

end