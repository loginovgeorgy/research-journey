function main()
% close all
figure('position', [1         399         560         542])
    addpath(genpath('utils'))
    path = 'data';
solu_value = load(fullfile(path,'solu_01.mat'));
stack = double(solu_value.solu_value);
nx = 70;
ny = 48;
j_snap = 1;
img = reshape(stack(j_snap, :), ny, nx);
ax1 = axes('position', [0.1300    0.4446    0.7750    0.4804]);
ax2 = axes('position', [0.1300    0.1845    0.7750    0.2011], 'nextplot', 'add');
contourf(img, 'linecolor', 'none', 'tag', 'p_snapshot', 'parent', ax1);
axis(ax1, 'tight')
plot(max(stack, [], 2), 'color', 'k', 'parent', ax2);
axis(ax2, 'tight')
plot([1,1], get(ax2,'ylim'), 'tag', 'j_snap')
colormap(redblue)
slider = uicontrol('style', 'slider', 'SliderStep', [.01 .1],'min', 1, 'max', 8750, 'value', 1, 'position', [65    20   441    20], 'callback',...
    @update);
function update(varargin)
    j_snap = round(get(slider, 'value'));
    img = reshape(stack(j_snap, :), ny, nx);
    img = img/max(abs(stack(:)));
    a = ones(3,3);
    img = filter2(a, img, 'same');
    set(findobj(gcf,'tag', 'p_snapshot'), 'zdata', img)
    set(findobj(gcf,'tag', 'j_snap'), 'xdata', j_snap*[1,1])
    title(ax2, num2str(j_snap))
end

end