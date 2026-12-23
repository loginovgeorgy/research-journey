clear variables;close all;
% path_2_solution = 'data';
% % path_2_solution = 'data';
% files = dir(fullfile(path_2_solution, '*.mat'));
% files = struct2cell(files)';
% files = fullfile(path_2_solution, files(:,1));
% fullstack = [];
% snapshot = [];
% for k = 1:length(files)
%     solu = load(files{k});
%     snapshot = cat(1, snapshot, max(abs(solu.solu_value)));
%     fullstack = cat(1, fullstack, prepare_fullstack(abs(solu.solu_value), 1, 'mean'));
% end
% snapshot = max(snapshot);
% snapshot = reshape(snapshot, 48, 70);
% save('fullstack_grid_search', 'fullstack', 'snapshot')
%%
fullstack_iso = load('fullstack_iso');
fullstack_iso = fullstack_iso.fullstack;
fullstack = load('fullstack_grid_search');
fullstack = fullstack.fullstack;
fs = fullstack/max(abs(fullstack(:)));
events = load('events');
events = events.events;
j_snap = events(:,end-2);
time = (1:length(fs))*.002;

fs(end-8751:end) = fs(end-8751:end) + .1;
plot(time,fs);hold on;
plot(time(j_snap), fs(j_snap), 'pr')

dx = 1/ max(time(:));
R = .015;
for je = 1:size(events,1);
m = events(je, 4:9);
m = moment_convert(m);
[u,vij1,vij2] = focal_projection(m);
u = sign(u);
% if sum(m(:)) == 3 
    
u(50,50)=-rand;
% end
contourf(R*vij1/dx/2 + time(j_snap(je)),R*vij2 + fs(j_snap(je)),u,'linecolor', 'none');
end
colormap(redblue)
xlabel('time, s')
% contourf(vij1 + j_snap(je),vij2/dx + 0*fs(j_snap(je)),u,'linecolor', 'none');
set(gcf,'position', [2138         558        1613         420])
set(gca,'ylim', [.2 1],'xlim',[0 175], 'position',[0.0490    0.1100    0.9281    0.8150])
% plot(49*cos(linspace(0,2*pi)) + 51, 49*sin(linspace(0,2*pi)) + 51, 'k')
% plot(fullstack_iso/360);hold on
% DetectionTime, s	East, m	North, m	 Mxx	 Myy	 Mzz	 Myz	 Mxz	 Mxy	 ISO	 DC	 CLVD	Sample N	File N	AbsSample N	East N	North N
%%

figure('color', [1 1 1], 'position', [680   427   788   551]);
% contourf(snapshot)
[~, c] = max(events(:,10:12), [], 2);
cc = unique(c);
color = redblue(3);
type = {'s', '^', 'o'};
h = [];
for i = 1:length(cc)
    x = events(c==cc(i),2);
    y = events(c==cc(i),3);
    h1 = plot(x, y, ...
        'marker', type{i}, 'linestyle', 'none',...
        'markerfacecolor', color(i, :),...
        'markeredgecolor', 'k');hold on
    text(x,y,num2str(i))
    h = cat(2, h, h1);
end
legend (h, {'iso', 'dc', 'clvd'})
grid on;
set(gca, 'xticklabel', sprintf('%.f\n', get(gca,'xtick')));
set(gca, 'yticklabel', sprintf('%.f\n', get(gca,'ytick')));
xlabel('East, m')
ylabel('North, m')
%%
figure('color', [1 1 1], 'position', [680   427   788   551]);
% contourf(snapshot)
% [~, c] = max(events(:,10:12), [], 2);
c = events(:, 14);
cc = unique(c);
color = parula(10);
h = [];
for i = 1:length(cc)
    x = events(c==cc(i),2);
    y = events(c==cc(i),3);
    h1 = plot(x, y, ...
        'marker', 'o', 'linestyle', 'none',...
        'markerfacecolor', color(i, :),...
        'markeredgecolor', 'k',...
        'markersize', 15);hold on
    text(x,y,num2str(i))
    h = cat(2, h, h1);
end

legend (h, cellfun(@(x) sprintf('file %.f', x), num2cell(1:length(cc)), 'UniformOutput', false))
grid on;
set(gca, 'xticklabel', sprintf('%.f\n', get(gca,'xtick')));
set(gca, 'yticklabel', sprintf('%.f\n', get(gca,'ytick')));
xlabel('East, m')
ylabel('North, m')
%%
figure('color', [1 1 1], 'position', [680   427   788   551]);
% contourf(snapshot)
% [~, c] = max(events(:,10:12), [], 2);
c = events(:, 14);
cc = unique(c);
color = parula(10);
h = [];
for i = 1:size(events, 1)
    x = events(i,2);
    y = events(i,3);
    
    m = events(i, 4:9);
    m = moment_convert(m);
    [u,vij1,vij2] = focal_projection(m);
    u = sign(u);
%     if sum(m(:)) == 3
        
        u(50,50)=-rand;
%     end
    R = 10;
    
    contourf(R*vij1 + x,R*vij2 + y,u,'linecolor', 'none');hold on;
    plot(R*cos(linspace(0,2*pi)) + x, R*sin(linspace(0,2*pi)) + y, 'k');
    text(x,y,num2str(i))
end
colormap(redblue)
grid on;
set(gca, 'xticklabel', sprintf('%.f\n', get(gca,'xtick')));
set(gca, 'yticklabel', sprintf('%.f\n', get(gca,'ytick')));
xlabel('East, m')
ylabel('North, m')