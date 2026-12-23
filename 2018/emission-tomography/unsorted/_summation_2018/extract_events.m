clear variables
close all;
table_events = load('data', '-mat');
path = 'data';
path2save = 'data';
files = dir(fullfile(path,'*.mat'));
files = struct2cell(files);
files = fullfile(path,files(1,:));

table_events = table_events.data;
ar_time = cell2mat(table_events(:,2));
ns = 8751;
file_n = floor(ar_time/ns) + 1;
interval = (0:1023) -  128;
for i = 1:length(ar_time)
    data = load(files{1,file_n(i)});
    traces = data.Data;
    j_snap = ar_time(i) - (file_n(i) - 1)* ns;
    add = 0;
    if max(interval + j_snap) > ns
        data2 = load(files{1,file_n(i) + 1});
        traces = cat(1, traces, data2.Data);
        
    end
    
    if min(interval + j_snap) < 1
        data2 = load(files{1,file_n(i) - 1});
        traces = cat(1, data2.Data, traces);
        add = ns;
    end
    
    data.Data = traces(interval + j_snap + add, :);
    save(fullfile(path2save, sprintf('event_%06.f.mat',ar_time(i) )), 'data', 'j_snap')
end
