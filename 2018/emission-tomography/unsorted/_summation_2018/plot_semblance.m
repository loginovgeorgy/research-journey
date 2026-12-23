function plot_semblance(varargin)
if length(varargin) < 1
    reset = 1;
else
    reset = boolean(varargin{1});
end
addpath(genpath('getProminenceCPP_220218'));
addpath(genpath('utils'));
addpath(genpath('data'));
% path_2_solution = 'data';
path_2_solution = 'data';

% path_2_dataset = 'data';
% NS = 8751;
path_2_dataset = 'data';
NS = 1024;
path_2_velmod = 'data';
weight_model_path = 'data';
moment_model_path = 'data';

files_data = dir(fullfile(path_2_dataset, '*.mat'));
files_solution = dir(fullfile(path_2_solution, '*.mat'));
tabledata = struct2cell(files_data)';
%%%%%%
if reset
    delete(findobj('tag', 'surface_micro'))
end
main_name = sprintf('micro_%.f',length(findobj('type', 'figure','tag', 'surface_micro')));
fig = figure('color', [1 1 1], 'position', [1921 31 1920 973], 'name', main_name, 'tag', 'surface_micro');


axes('parent',fig ,'position',[0.04 0.4 0.35 0.55], ...
    'tag', 'ax_snapshot', 'nextplot', 'add','ButtonDownFcn',@get_node_no);
axes('parent',fig ,'position',[0.04 0.2 0.35 0.1], ...
    'tag', 'ax_fullstack', 'nextplot', 'add','ButtonDownFcn',@get_snap_no);
axes('parent',fig ,'position',[0.04 0.05 0.35 0.1], ...
    'tag', 'ax_stack', 'nextplot', 'add');

axes('parent',fig ,'position',[0.45 0.4 0.3 0.55], ...
    'tag', 'ax_traces', 'nextplot', 'add','ButtonDownFcn',@get_snap_no);

axes('parent',fig ,'position',[0.78    0.65    0.0800    0.1500], ...
    'tag', 'ax_moment_synth', 'nextplot', 'add', 'XColor', 'none', 'YColor', 'none');
axes('parent',fig ,'position',[0.86    0.65    0.0800    0.1500], ...
    'tag', 'ax_moment_mti', 'nextplot', 'add', 'XColor', 'none', 'YColor', 'none');

axes('parent',fig ,'position',[0.78    0.8    0.0800    0.1500], ...
    'tag', 'ax_amplitudes_synth', 'nextplot', 'add', 'XColor', 'none', 'YColor', 'none');
axes('parent',fig ,'position',[0.86    0.8    0.0800    0.1500], ...
    'tag', 'ax_amplitudes_mti', 'nextplot', 'add', 'XColor', 'none', 'YColor', 'none');

uitable('parent',fig ,'units',...
    'normalized', 'Position', [0.465   0.0452    0.08    0.3216], ...
    'data', tabledata(:,1), ...
    'tag', 'tb_files', ...
    'CellSelectionCallback',@load_data);

% tb_events
ColumnName = {'','t0', 'x', 'y', 'Mxx', 'Myy', 'Mzz', 'Myz', 'Mxz', 'Mxy', 'ISO', 'DC', 'CLVD', 'File'};
ColumnEditable = false(1, length(ColumnName));
ColumnEditable(1) = true;

uitable('parent',fig ,'units', 'normalized', 'Position', [0.55 0.0452 0.35 0.3216], ...
    'data', {}, ...
    'tag', 'tb_events', ...
    'ColumnName', ColumnName,...
    'columnwidth', {40},...
    'ColumnEditable', ColumnEditable);

% ui_gain
uicontrol('units', 'normalized', 'position', [0.45 0.9558  0.03 0.0200],...
    'style', 'edit','string','1', 'tag', 'ui_gain', 'callback', @show_traces);
uicontrol('units', 'normalized', 'position', [0.4812    0.9558    0.03   0.0200],...
    'style', 'text','string','gain', 'tag', 'tx_gain');

% ttcurve
uicontrol('units', 'normalized', 'position', [0.6594    0.9563    0.0300    0.0200],...
    'style', 'edit','string','64', 'tag', 'ui_hleft', 'callback', @show_travel_time);
uicontrol('units', 'normalized', 'position', [0.6894    0.9563    0.0300    0.0200],...
    'style', 'edit','string','128', 'tag', 'ui_hright', 'callback', @show_travel_time);
uicontrol('units', 'normalized', 'position', [0.7194    0.9563    0.0300    0.0200],...
    'style', 'text','string','interval', 'tag', 'tx_interv');

% ui_filter
uicontrol('units', 'normalized', 'position', [.4 .17 0.03 0.02],...
    'style', 'edit','string','1', 'tag', 'ui_filter', 'callback', @update_stack);
uicontrol('units', 'normalized', 'position',[.43 .17 0.03 0.02],...
    'style', 'text','string','filter length', 'tag', 'tx_filter');
% checkbox
uicontrol('units', 'normalized', 'position', [.4 .11 0.06 0.02],...
    'style', 'checkbox','string', 'apply moveout', ...
    'tag', 'ui_moveout',...
    'callback', @update_gui);

% popupmenu
uicontrol('units', 'normalized', 'position', [.4 .09 0.03 0.02],...
    'style', 'popupmenu','string', {'iso';'smti';}, ...
    'tag', 'ui_snap_model',...
    'callback', @update_snapshot);
uicontrol('units', 'normalized', 'position', [.43 .09 0.03 0.02],...
    'style', 'text','string','model', 'tag', 'tx_snm');
uicontrol('units', 'normalized', 'position', [.4 .07 0.03 0.02],...
    'style', 'popupmenu','string', {'scale';'none';'max';'mean';'std'; }, ...
    'tag', 'ui_snap',...
    'callback', @update_snapshot);
uicontrol('units', 'normalized', 'position', [.43 .07 0.03 0.02],...
    'style', 'text','string','snapshot', 'tag', 'tx_sn');

uicontrol('units', 'normalized', 'position', [.4 .05 0.03 0.02],...
    'style', 'popupmenu','string',{'max';'sum';'mean';'std'}, ...
    'tag', 'ui_det',...
    'callback', @update_stack);
uicontrol('units', 'normalized', 'position', [.43 .05 0.03 0.02],...
    'style', 'text','string','stack', 'tag', 'tx_df');

% save load add
uicontrol('units', 'normalized', 'position', [0.9    0.3462    0.0300    0.0200],...
    'style', 'pushbutton','string','add', ...
    'tag', 'ui_event',...
    'callback', @add_event);
uicontrol('units', 'normalized', 'position', [0.9    0.3262    0.0300    0.0200],...
    'style', 'pushbutton','string','save', ...
    'tag', 'ui_sevent',...
    'callback', @save_events);
uicontrol('units', 'normalized', 'position', [0.9    0.3062    0.0300    0.0200],...
    'style', 'pushbutton','string','load', ...
    'tag', 'ui_sload',...
    'callback', @load_events);

panel1 = uipanel('parent', fig ,'units', 'normalized', ...
    'Position', [0.78 0.4 0.2 0.25], ...
    'title', 'moment');
set(panel1, 'units', 'normalized')
% moment
uicontrol('parent', panel1,...
    'units', 'normalized',...
    'position', [0 0.9    0.4    0.1],...
    'style', 'slider','string','sdsd', ...
    'tag', 'ui_slide_azimuth',...
    'min', 0, 'max', 2*pi, 'value', 0,...
    'callback', @change_moment);
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.4 0.9 0.15 0.1],...
    'style', 'text','string','azimuth', 'tag', 'tx_azimuth');
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.55 0.9 0.15 0.1],...
    'style', 'edit','string','0', 'tag', 'ui_edit_azimuth',...
    'callback', @change_moment_edit);
uicontrol('parent', panel1,...
    'units', 'normalized',...
    'position', [0 0.8    0.4    0.1],...
    'style', 'slider','string','sdsd', ...
    'tag', 'ui_slide_polar',...
    'min', -pi/2, 'max', pi/2, 'value', 0,...
    'callback', @change_moment);
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.4 0.8 0.15 0.1],...
    'style', 'text','string','polar', 'tag', 'tx_polar');
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.55 0.8 0.15 0.1],...
    'style', 'edit','string','0', 'tag', 'ui_edit_polar',...
    'callback', @change_moment_edit);

uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.0 0.7 0.2 0.1],...
    'style', 'popupmenu','string',{'iso';'dc';'clvd';}, ...
    'tag', 'ui_moment_type',...
    'callback', @change_moment);
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.2 0.7 0.2 0.1],...
    'style', 'text','string','type', 'tag', 'tx_moment_type');
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.4 0.7 0.4 0.1],...
    'style', 'checkbox','string', 'only sign', ...
    'tag', 'ui_moment_sign',...
    'callback', @change_moment);
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.0 0.0 0.4 0.1],...
    'style', 'pushbutton','string', 'update solu', ...
    'tag', 'ui_update_solu',...
    'callback', @update_solu);
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.0 0.6 0.4 0.1],...
    'style', 'radiobutton','string', 'apply synth', ...
    'tag', 'ui_moment_apply_synth',...
    'callback',...
    'set(findobj(gcf, ''tag'', ''ui_moment_apply_mti''), ''value'', 0);');
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.0 0.5 0.4 0.1],...
    'style', 'radiobutton','string', 'apply mti', ...
    'tag', 'ui_moment_apply_mti',...
    'value', 1,...
    'callback', 'set(findobj(gcf, ''tag'', ''ui_moment_apply_synth''), ''value'', 0);');
uicontrol('parent', panel1,...
    'units', 'normalized', 'position', [0.0 0.4 0.4 0.1],...
    'style', 'checkbox','string', 'do smti', ...
    'tag', 'ui_smti',...
    'callback', @extract_amplitudes);

    function load_data(varargin)
        if length(varargin) > 1
            files = varargin{2}.Indices(1,1);
        else
            files = 1;
        end
        files = min(files):max(files);
        solu.j_snap = 1;
        solu.j_node_x = 1;
        solu.j_node_y = 1;
        traces = [];
        j_moment= [];
        stack = [];
        solu.t0 =(min(files) - 1)*NS ;
        h = waitbar(0,'Please wait...', 'tag', 'waitbar');
        %         try
        for j = 1:length(files)
            sdata_ = load(fullfile(path_2_dataset, files_data(files(j)).name));
            sdata_ = sdata_.data;
%             solu_ = load(fullfile(path_2_solution, files_solution(files(j)).name));
            traces = cat(1, traces, sdata_.Data);
%             j_moment = cat(1, j_moment, solu_.solu_jmoment);
%             stack = cat(1, stack, solu_.solu_value);
            %                 solu.stack = cat(1, solu.stack, solu_.stack);
            waitbar(j / length(files), h)
        end
%         catch
%             return
%         end
        delete(h)
        vm = load(path_2_velmod);
%         wm = load(weight_model_path);
%         mm = load(moment_model_path);
        solu.filename = files_data(files(j)).name;
        solu.nx = 70;
        solu.ny = 48;
        solu.dt = .002;
        solu.traces = traces;
        
        if size(sdata_.rec, 2) == 2
            solu.rec = cat(2, sdata_.rec, zeros(size(sdata_.rec,1),1));
        else
            solu.rec = sdata_.rec;
        end
        
        solu.X = reshape(vm.xys(:,1), solu.ny, solu.nx);
        solu.Y = reshape(vm.xys(:,2), solu.ny, solu.nx);
        solu.XY = vm.xys;
        solu.Z = vm.ZS;
        inds = 1:size(vm.xys,1);
        inds = reshape(inds, [],1);
        inds = reshape(inds,...
            solu.ny, solu.nx);
        solu.indices = inds;
        solu.travel_times = int_travel_times(vm.travel_times, solu.dt);
        
        solu.moment = [1, 1, 1, 0, 0, 0,];
        solu.moment_smti = [1, 1, 1, 0, 0, 0,];
        
        solu.traces = prepare_traces(solu.traces, solu.dt);
%         solu.wm = wm;
%         solu.mm = mm;
%         solu.stackm = stack;
%         solu.j_moment = j_moment;
        solu = create_solu(solu);
        set(fig, 'userdata', solu)
        update_stack()
        update_gui();
    end

    function solu = create_solu(solu)

        solu.sou = [solu.X(solu.j_node_y, solu.j_node_x), solu.Y(solu.j_node_y, solu.j_node_x), solu.Z];
        solu.amp = 1;
        solu.weight = ones(size(solu.travel_times));
        
        solu.travel_time = solu.travel_times(:, solu.indices(solu.j_node_y, solu.j_node_x));
        solu.moveout = moveout_correction(solu.traces, solu.travel_time);
        
        stacks_iso0 = summation(...
            solu.traces,...
            solu.travel_times,...
            solu.weight);
        n = sum(abs(solu.weight));
        solu.stacks_iso0 = stacks_iso0./repmat(n(:)', size(stacks_iso0,1), 1);
%         solu.stacks_iso0 = solu.stackm;
        solu.stacks0 = solu.stacks_iso0;
        solu.stacks_iso = solu.stacks_iso0;
        
        solu.events = nan(length(solu.stacks0), 9);
    end

    function update_solu(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        if get_check_value('ui_moment_apply_mti')
            moment = solu.moment_smti;
            type = 'dc';
        else
            [m, ~] = get_moment();
            solu.moment = moment_convert(m);
            moment = solu.moment;
            type = get_popup_value('ui_moment_type');
        end
        
        solu.sou = [solu.X(solu.j_node_y, solu.j_node_x), solu.Y(solu.j_node_y, solu.j_node_x), solu.Z];
        weight = ones(360, size(solu.XY,1));
        for i =1: size(solu.XY,1)
            amp = vvp_amplitudes([solu.XY(i,:) solu.Z], solu.rec, moment);
            weight(:,i) = get_weight(amp, type);
        end
        solu.amp = amp;
        solu.weight = weight;
        
        solu.travel_time = solu.travel_times(:, solu.indices(solu.j_node_y, solu.j_node_x));
        solu.moveout = moveout_correction(solu.traces, solu.travel_time);
        
        stacks0 = summation(...
            solu.traces,...
            solu.travel_times,...
            solu.weight);
        n = sum(abs(solu.weight));
        solu.stacks0 = stacks0./repmat(n(:)', size(stacks0,1), 1);
        
        set(gcf, 'userdata', solu)
        update_stack()
        update_gui();
    end

    function update_stack(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        wind = get_edit_value('ui_filter');
        type = get_popup_value('ui_det');
        
        solu.fullstack_iso = prepare_fullstack(solu.stacks_iso0, wind, type);
        solu.fullstack = prepare_fullstack(solu.stacks0, wind, type);
        
        stacks = moving_average(abs(solu.stacks0), wind);
        stacks_iso = moving_average(abs(solu.stacks_iso0), wind);
        
        solu.stacks = reshape(stacks, length(solu.traces),...
            solu.ny, solu.nx);
        
        solu.stacks_iso = reshape(stacks_iso, length(solu.traces),...
            solu.ny, solu.nx);
        
        set(gcf, 'userdata', solu)
        
        update_snapshot();
        show_fullstack();
        show_snapshot();
    end

    function update_snapshot(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        type = get_popup_value('ui_snap');
        cur_snap = squeeze(solu.stacks(solu.j_snap, :, :));
        solu.snapshot = prepare_snapshot(cur_snap, type);
        
        cur_snap = squeeze(solu.stacks_iso(solu.j_snap, :, :));
        solu.snapshot_iso = prepare_snapshot(cur_snap, type);
        
        set(gcf, 'userdata', solu)
        show_snapshot()
    end

    function update_gui(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        show_fullstack();
        show_snapshot();
        show_traces();
        show_travel_time();
        show_location();
%         show_snap()
%         show_sdata()
%         plot_peak()
%         plot_node()
%         obj = findobj('tag', 'ax_det', 'parent', gcf);
%         set(get(obj, 'children'),'ButtonDownFcn',@get_snap_no)
%         
%         obj = findobj('tag', 'ax_snap', 'parent', gcf);
%         set(get(obj, 'children'),'ButtonDownFcn',@get_node_no)
%         xlabel(findobj('tag', 'ax_snap', 'parent', gcf), 'east, j')
%         ylabel(findobj('tag', 'ax_snap', 'parent', gcf), 'north, j')
%         
%         xlabel(findobj('tag', 'ax_det', 'parent', gcf), 'time, j')
%         ylabel(findobj('tag', 'ax_det', 'parent', gcf), 'semplance')
%         
%         xlabel(findobj('tag', 'ax_sdata', 'parent', gcf), 'time, j')
%         ylabel(findobj('tag', 'ax_sdata', 'parent', gcf), 'rec')
    end

    function update_weight(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        if get_check_value('ui_moment_apply_mti')
            moment = solu.moment_smti;
            type = 'dc';
        else
            [m, ~] = get_moment();
            solu.moment = moment_convert(m);
            moment = solu.moment;
            type = get_popup_value('ui_moment_type');
        end
        
        
        solu.sou = [solu.X(solu.j_node_y, solu.j_node_x), solu.Y(solu.j_node_y, solu.j_node_x), solu.Z];

        amp = vvp_amplitudes(solu.sou, solu.rec, moment);
        weight = get_weight(amp, type);

        solu.amp = amp;
        solu.weight = weight;
        set(gcf, 'userdata', solu)
    end

    function show_stack()
        ax2 = findobj('tag', 'ax_stack', 'parent', gcf);
        if isempty(ax2); return; end
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        stack_iso = squeeze(solu.stacks_iso(:, solu.j_node_y, solu.j_node_x));
        stack = squeeze(solu.stacks(:, solu.j_node_y, solu.j_node_x));
        
        obj_iso = findobj('tag', 'p_stack_iso', 'parent', ax2);
        obj_new = findobj('tag', 'p_stack', 'parent', ax2);
        if ~isempty(obj_iso)
            set(obj_iso, 'ydata', stack_iso)
            set(obj_new, 'ydata', stack)
        else
            plot(stack_iso, 'parent', ax2, 'color', [1 1 1]*.5, 'tag', 'p_stack_iso','ButtonDownFcn', @get_snap_no)
            plot(stack, 'parent', ax2, 'color', [1 0 0]*.5, 'tag', 'p_stack','ButtonDownFcn', @get_snap_no)
        end
        
        v2 = [stack_iso(:); stack(:)];
        set(ax2, 'xlim', [1, length(stack_iso)], 'ylim', [min(v2) max(v2)])
        
    end

    function show_fullstack(varargin)
        ax1 = findobj('tag', 'ax_fullstack', 'parent', gcf);
        if isempty(ax1); return; end
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        
        obj_fullstack_iso = findobj('tag', 'p_fullstack_iso', 'parent', ax1);
        obj_fullstack = findobj('tag', 'p_fullstack', 'parent', ax1);
        if ~isempty(obj_fullstack_iso)
            set(obj_fullstack_iso, 'ydata', solu.fullstack_iso)
            set(obj_fullstack, 'ydata', solu.fullstack)
        else
            plot(solu.fullstack_iso, 'parent', ax1, 'color', [1 1 1]*.5, 'tag', 'p_fullstack_iso','ButtonDownFcn', @get_snap_no)
            plot(solu.fullstack, 'parent', ax1, 'color', [1 0 0]*.5, 'tag', 'p_fullstack','ButtonDownFcn', @get_snap_no)
            legend(ax1, 'iso','mt')
        end
        
        v1 = [solu.fullstack_iso(:); solu.fullstack(:)];
        set(ax1, 'xlim', [1, length(solu.fullstack_iso)], 'ylim', [max([0, median(v1)]) max(v1)])
        show_stack();
    end

    function show_snapshot(varargin)
        ax = findobj('tag', 'ax_snapshot', 'parent', gcf);
        if isempty(ax); return; end
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        objm = findobj(gcf, 'tag', 'ui_snap_model');
        types = get(objm, 'string');
        switch types{get(objm, 'value')}
            case 'iso'
                snapshot = solu.snapshot_iso;
            case 'smti'
                snapshot = solu.snapshot;
        end

        [~, loc_y] = max(abs(snapshot(:)));
        loc_x = floor(loc_y/size(snapshot, 1));
        loc_y = loc_y - loc_x*size(snapshot, 1);
        loc_x = loc_x + 1;

        obj = findobj('tag', 'p_snapshot', 'parent', ax);
        obj2 = findobj('tag', 'p_location_max', 'parent', ax);
        if ~isempty(obj)
            switch get(obj, 'type')
                case 'contour'
                    set(obj, 'zdata', snapshot)
                otherwise
                    set(obj, 'cdata', snapshot)
            end
            set(obj2, 'xdata', loc_x, 'ydata', loc_y);
        else
            contourf(snapshot, 'parent', ax, 'linecolor', 'none', 'tag', 'p_snapshot','ButtonDownFcn',@get_node_no)
            plot(loc_x,loc_y, 'parent', ax,...
                'marker', 'p',...
                'markerfacecolor', 'none',...
                'markeredgecolor', 'k', ...
                'tag', 'p_location_max',...
                'markersize', 10,...
                'ButtonDownFcn',@get_node_no)
            plot(loc_x,loc_y, 'parent', ax,...
                'marker', '.',...
                'markerfacecolor', 'none',...
                'markeredgecolor', [0 1 0], ...
                'tag', 'p_location_max',...
                'markersize', 10,...
                'ButtonDownFcn',@get_node_no)
        end
        colormap(ax, redblue(200))
        set(ax, 'ydir', 'normal', 'xlim', [1 size(solu.snapshot,2)], 'ylim', [1 size(solu.snapshot,1)])
    end

    function show_travel_time(varargin)
        ax1 = findobj('tag', 'ax_traces', 'parent', gcf);
        if isempty(ax1); return; end
        ax2 = findobj('tag', 'ax_fullstack', 'parent', gcf);
        if isempty(ax2); return; end
        ax3 = findobj('tag', 'ax_stack', 'parent', gcf);
        if isempty(ax3); return; end
        
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        ns = size(solu.traces,1);
        nr = size(solu.traces,2);
        
        if get_check_value('ui_moveout')
            travel_time = nan(nr, 1);
        else
            travel_time = solu.travel_time;
        end
        peak = solu.j_snap;
        hmin = get_edit_value('ui_hleft');
        hmax = get_edit_value('ui_hright');
        
        travel_time = travel_time - nanmin(travel_time);
        tt_max = nanmax(travel_time);
        tt_prev = round(tt_max/2);
        travel_time = travel_time + peak;
        x_min = max([hmin tt_prev]);
        x_min = max([1 peak - x_min]);
        
        x_max = max([hmax tt_max]);
        x_max = min([ns peak + x_max]);
        
        xlim = [x_min, x_max];
        
        obj_peak = findobj(gcf, 'tag', 'p_peak');
        obj_peak2 = findobj(gcf, 'tag', 'p_peak2');
        obj_peak3 = findobj(gcf, 'tag', 'p_peak3');
        obj_travel_time = findobj('tag', 'p_travel_time', 'parent', ax1);
        
        if ~isempty(obj_peak)
            set(obj_travel_time, 'xdata', travel_time)
            set(obj_peak, 'xdata', peak*[1 1], 'ydata', get(ax1, 'ylim'))
            set(obj_peak2, 'xdata', peak*[1 1], 'ydata', get(ax2, 'ylim'))
            set(obj_peak3, 'xdata', peak*[1 1], 'ydata', get(ax3, 'ylim'))
        else
            plot(travel_time, 1:nr,'parent', ax1,...
                'linewidth', 1,...
                'tag', 'p_travel_time',...
                'color', [1 1 1]*.3,'ButtonDownFcn', @get_snap_no)
            
            plot(peak*[1, 1], [1, nr],'parent', ax1,...
                'linewidth', 1,...
                'tag', 'p_peak',...
                'color', [0 1 0]*1,'ButtonDownFcn', @get_snap_no)
            plot(peak*[1, 1], get(ax2, 'ylim'),'parent', ax2,...
                'linewidth', 1,...
                'tag', 'p_peak2',...
                'color', [0 1 0]*1,'ButtonDownFcn', @get_snap_no)
            plot(peak*[1, 1], get(ax3, 'ylim'),'parent', ax3,...
                'linewidth', 1,...
                'tag', 'p_peak3',...
                'color', [0 1 0]*1,'ButtonDownFcn', @get_snap_no)
        end
        
        colormap(ax1, redblue(200))
        set(ax1, 'ydir', 'normal', 'xlim', xlim)
    end

    function show_traces(varargin)
        ax = findobj('tag', 'ax_traces', 'parent', gcf);
        if isempty(ax); return; end
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        if get_check_value('ui_moveout')
            traces = solu.moveout;
        else
            traces = solu.traces;
        end
        
        gain = get_edit_value('ui_gain');
        ns = size(traces, 1);
        nr = size(traces, 2);
        mu = mean(traces(:));
        sg = 2*max(traces(:));
        traces = (traces - mu) / (sg);
        
        if get_check_value('ui_moment_apply_synth') || get_check_value('ui_moment_apply_mti')
            if any(size(solu.weight) == 1)
                weight = solu.weight;
            else
                weight = solu.weight(:, solu.indices(solu.j_node_y, solu.j_node_x));
            end
%             traces = traces.*repmat(weight(:)', size(traces,1), 1);
        end
        
        traces = traces * gain;
        
        obj_traces = findobj('tag', 'p_traces', 'parent', ax);
        
        if ~isempty(obj_traces)
            set(obj_traces, 'cdata', traces')
        else
            imagesc(traces', 'parent', ax, 'tag', 'p_traces','ButtonDownFcn', @get_snap_no)
        end
        
        colormap(ax, redblue(200))
        set(ax, 'ydir', 'normal', 'ylim', [1, nr], 'xlim', [1, ns], 'clim', [-1, 1])
        show_travel_time();
    end

    function show_location(varargin)
        ax = findobj(gcf, 'tag', 'ax_snapshot');
        if isempty(ax); return; end
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        solu = get(gcf,'userdata');
        x = solu.j_node_x;
        y = solu.j_node_y;
        
        obj = findobj('tag', 'p_location', 'parent', ax);
        if ~isempty(obj)
            set(obj, 'xdata', x, 'ydata', y)
        else
            plot(x,y, 'parent', ax,...
                'marker', 's',...
                'markerfacecolor', 'none',...
                'markeredgecolor', 'k', ...
                'tag', 'p_location',...
                'markersize', 20,...
                'ButtonDownFcn',@get_node_no)
            plot(x,y, 'parent', ax,...
                'marker', '.',...
                'markerfacecolor', 'none',...
                'markeredgecolor', [0 1 0], ...
                'tag', 'p_location',...
                'markersize', 20,...
                'ButtonDownFcn',@get_node_no)
        end
        
        title(ax, sprintf('node: %.f, %.f', x, y))
    end

    function extract_amplitudes(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        peak = solu.j_snap;
        interval = peak + (-5:5);
        interval(interval < 1) = [];
        interval(interval > size(solu.moveout,1)) = [];
        
        amplitude = solu.moveout;
%         amplitude = moving_average(amplitude, 200);
        amplitude = amplitude(interval, :);
        
        abs_amplitude = abs(amplitude);
        sign_amplitude = sign(amplitude);
        sign_amplitude = sign_amplitude(:);
        ij = 0:size(amplitude,1):((size(amplitude,2) - 1)*size(amplitude,1));
        [val, ind] = max(abs_amplitude);
        val = moving_average(val, 20);
        val = val(:).*sign_amplitude(ij + ind);
        
        
%         val = val / max(abs(val(:)));
%         val(abs(val) < .5) = 0;
        
        ax = findobj(gcf, 'tag', 'ax_amplitudes_mti');
        plot_amplitudes(ax, val, solu.rec, solu.sou)
        
        if ~ get_check_value('ui_smti')
            return
        end
        [AGp, ~] = get_operator(solu.rec, solu.sou);
        AGp = AGp(3:3:end, :);
        mti = smti(AGp, val);
        mti  = mti/max(abs(mti(:)));
        solu.moment_smti = mti;
        set(gcf, 'userdata', solu)
        
        m = moment_convert(mti);
        
        u = focal_projection(m);
        
        if get_check_value('ui_moment_sign')
            u = sign(u);
        end
        
        ax = findobj(gcf, 'tag', 'ax_moment_mti');
        plot_beach_ball(ax, u);
    end

    function [x, y] = get_current_point()
        
        cp = get(gca, 'CurrentPoint');
        x = (cp(1,1));
        y = (cp(1,2));
        xlim = get(gca, 'xlim');
        ylim = get(gca, 'ylim');
        if (x < min(xlim))
            x = min(xlim);
        end
        
        if (x > max(xlim))
            x = max(xlim);
        end
        
        if (y < min(ylim))
            y = min(ylim);
        end
        
        if (y > max(ylim))
            y = max(ylim);
        end
    end

    function get_snap_no(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        [x, ~] = get_current_point();
        x = round(x);
        solu.j_snap = x;
        
        solu.snapshot_iso = prepare_snapshot(squeeze(solu.stacks_iso(solu.j_snap, :, :)));
        solu.snapshot = prepare_snapshot(squeeze(solu.stacks(solu.j_snap, :, :)));
        
        set(gcf, 'userdata', solu);
        show_snapshot();
        show_travel_time();
        extract_amplitudes();
    end

    function get_node_no(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        [x, y] = get_current_point();
        x = round(x);
        y = round(y);
        
        
        solu.j_node_x = x;
        solu.j_node_y = y;
        
        solu.travel_time = solu.travel_times(:, solu.indices(solu.j_node_y, solu.j_node_x));
        solu.moveout = moveout_correction(solu.traces, solu.travel_time);
        
        solu.stack_iso = squeeze(solu.stacks_iso(:, solu.j_node_y, solu.j_node_x));
        solu.stack = squeeze(solu.stacks(:, solu.j_node_y, solu.j_node_x));
        
        solu.sou = [solu.X(solu.j_node_y, solu.j_node_x), solu.Y(solu.j_node_y, solu.j_node_x), solu.Z];
        
        set(gcf,'userdata', solu);
        
%         update_weight();
        if get_check_value('ui_moveout')
            show_traces()
        end
        show_location();
        show_stack();
        show_travel_time();
        change_moment();
        extract_amplitudes();
    end

    function val = get_popup_value(tag)
        obj = findobj(gcf, 'tag', tag);
        if isempty(obj); return;end
        string = get(obj, 'string');
        val = string{get(obj, 'Value')};
    end

    function val = get_check_value(tag)
        obj = findobj(gcf, 'tag', tag);
        if isempty(obj); return;end
        val = get(obj, 'Value');
    end

    function val = get_edit_value(varargin)
        val = 1;
        if length(varargin) < 1
            tag = 'ui_filter';
        else
            tag = varargin{1};
        end
        obj = findobj(gcf, 'tag', tag);
        if isempty(obj); return;end
        string = get(obj, 'string');
        try
            val = round(abs(str2double(string)));
        catch
            val = 1;
        end
        if isnan(val)
            val = 1;
        end
        
        set(obj, 'string', num2str(val))
    end

    function plot_events(varargin)
        if length(varargin) < 1
            obj = findobj('tag', 'tb_events', 'parent', gcf);
            data = get(obj, 'userdata');
            data = cell2mat(data(:,3:4));
        else
            data = varargin{1};
        end
        
        if length(varargin) < 2
            ax = findobj('tag', 'ax_snapshot', 'parent', gcf);
        else
            ax = varargin{2};
        end
        delete(findobj('tag', 'p_saved_events', 'parent', ax))
        plot(data(:,1),data(:,2), 'parent', ax,...
            'linestyle', 'none',...
            'marker', 'o',...
            'markerfacecolor', 'none',...
            'markeredgecolor', 'k', ...
            'tag', 'p_saved_events',...
            'markersize', 7,...
            'ButtonDownFcn',@get_node_no)
        
    end

    function add_event(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        obj = findobj('tag', 'tb_events', 'parent', gcf);
        data = get(obj, 'data');
        
        if isfield(solu, 'j_moment')
            j_sou = solu.indices(solu.j_node_y, solu.j_node_x);
            jm = solu.j_moment(solu.j_snap, j_sou);
            m = solu.mm.moment_model(j_sou).moment(jm,:);
            m = cell2mat(m(1:end-1));
%             m = moment_convert(m);
        else
            if get_check_value('ui_moment_apply_mti')
                m = solu.moment_smti;
            else
                [m, ~] = get_moment();
%                 m = moment_convert(m);
                
            end
        end
        

        [vol, dc, clvd] = mt_decomposition(moment_convert(m));
        new = [{true, solu.j_snap, solu.j_node_x, solu.j_node_y}, num2cell(m(:)'), ...
            num2cell(round([vol, dc, clvd])),...
            {solu.filename}];
        data = cat(1, new, data);
%         [~,ai] = unique(cell2mat(data(:,2)), 'rows');
%         data = data(ai, :);
        
        set(obj, 'userdata', data);
        set(obj, 'data', data);
        plot_events();
    end

    function save_events(varargin)
        extensions = {'*.t;'};
        obj = findobj('tag', 'tb_events', 'parent', gcf);
        data = get(obj, 'userdata');
        [FileName,PathName, FilterIndex] = uiputfile({'*.t;','Events table';...
            '*.*','All Files'},'Events table',...
            path_2_solution);
        switch extensions{FilterIndex}
            case '*.t;'
                save(fullfile(PathName, FileName), 'data');
        end
        
        
    end

    function load_events(varargin)
        extensions = {'*.t;'};
        [FileName,PathName,FilterIndex] = uigetfile({'*.t;','Events table';...
            '*.*','All Files'},'Events table',...
            path_2_solution);
        switch extensions{FilterIndex}
            case '*.t;'
                data = load(fullfile(PathName, FileName), '-mat');
                data = data.data;
        end
        data = sortrows(data, [14, 2]);
        obj = findobj('tag', 'tb_events', 'parent', gcf);
        set(obj, 'userdata', data);
        set(obj, 'data', data);
        plot_events();
    end

    function [m, to] = get_moment()
        obj_polar = findobj(gcf, 'tag', 'ui_slide_polar');
        obj_azimuth = findobj(gcf, 'tag', 'ui_slide_azimuth');
        azimuth = get(obj_azimuth, 'value');
        polar = get(obj_polar, 'value');
        edit_polar = findobj(gcf, 'tag', 'ui_edit_polar');
        edit_azimuth = findobj(gcf, 'tag', 'ui_edit_azimuth');
        set(edit_polar, 'string', sprintf('%.f', polar*180/pi))
        set(edit_azimuth, 'string', sprintf('%.f', azimuth*180/pi))
        
        obj_moment = findobj(gcf, 'tag', 'ui_moment_type');
        moment_types = get(obj_moment, 'string');
        switch moment_types{get(obj_moment, 'value')}
            case 'iso'
                m = [1 0 0;0 1 0;0 0 1];
                to = 0;
            case 'dc'
                m = [0 1 0;1 0 0;0 0 0];
                to = nan;
            case 'clvd'
                m = [-1 0 0;-1 0 0;0 0 2];
                to = nan;
        end
        
        Aa = [cos(azimuth) -sin(azimuth) 0 ;...
            sin(azimuth) cos(azimuth) 0 ;...
            0 0 1];
        Ap = [cos(azimuth) -sin(azimuth) 0 ;...
            0 1 0;...
            sin(azimuth) 0 cos(azimuth)];
        m = Aa*m*Aa';
%         m = Ap*m*Ap';
    end

    function change_moment_edit(varargin)
        tag = get(varargin{1}, 'tag');
        string = get(varargin{1}, 'string');
        try
            val = str2double(string);
        catch
            val = 0;
        end
        set(varargin{1}, 'string', num2str(val));
        switch tag
            case 'ui_edit_azimuth'
                set(findobj(gcf, 'tag', 'ui_slide_azimuth'), 'value', val*pi/180)
            case 'ui_edit_polar'
                set(findobj(gcf, 'tag', 'ui_slide_polar'), 'value', val*pi/180)
        end
        change_moment()
    end

    function change_moment(varargin)
        solu = get(gcf,'userdata');
        if isempty(solu); return; end
        
        if isfield(solu, 'j_moment')
            to = 0;
            j_sou = solu.indices(solu.j_node_y, solu.j_node_x);
            jm = solu.j_moment(solu.j_snap, j_sou);
            m = solu.mm.moment_model(j_sou).moment(jm,:);
            m = cell2mat(m(1:end-1));
            m = moment_convert(m);
        else
            [m, to] = get_moment();
        end
        
        u = focal_projection(m);
        
        if get_check_value('ui_moment_sign')
            u = sign(u);
            u(isnan(u)) = to; 
        end
        
        ax = findobj(gcf, 'tag', 'ax_moment_synth');
        plot_beach_ball(ax, u);
        
        v = vvp_amplitudes(solu.sou, solu.rec, m);

        
        ax = findobj(gcf, 'tag', 'ax_amplitudes_synth');
        plot_amplitudes(ax, v, solu.rec, solu.sou)
%         if get_edit_value('ui_moment_apply_synth')
%             update_gui()
%         end
    end

    function plot_amplitudes(ax, v, rec, sou)
        if isempty(ax);return;end
        tag = get(ax, 'tag');
        x = rec(:,1);
        y = rec(:,2);
        [xq, yq, vq] = prepare_grid(x,y,v);
        
        if get_check_value('ui_moment_sign')
            vq = sign(vq);
        end
        
        obj = findobj('tag', 'p_amplitudes', 'parent', ax);
        obj_sou = findobj('tag', 'p_amplitudes_sou', 'parent', ax);
        if ~isempty(obj)
            set(obj, 'zdata', vq);
            set(obj_sou, 'xdata', sou(1), 'ydata', sou(2));
        else
            contourf(xq, yq, vq, 'parent', ax, 'linecolor', 'none', 'tag', 'p_amplitudes');            
            plot(x,y,...
                'marker','^',...
                'markerfacecolor', 'k',...
                'markeredgecolor', 'k',...
                'linestyle', 'none',...
                'markersize', 1,...
                'parent', ax);
            
            plot(sou(1),sou(2),...
                'marker','.',...
                'markerfacecolor', [0 1 0],...
                'markeredgecolor', [0 1 0],...
                'linestyle', 'none',...
                'markersize', 2,...
                'parent', ax,...
                'tag', 'p_amplitudes_sou');
        end
        
        colormap(ax, redblue(200))
        set(ax, 'tag', tag, 'XColor', 'none', 'YColor', 'none', 'clim', [-1 1])
    end

    function plot_beach_ball(ax, u)
        if isempty(ax);return;end
        tag = get(ax, 'tag');
        
        obj = findobj('tag', 'p_beachball', 'parent', ax);
        if ~isempty(obj)
            set(obj, 'zdata', u);
        else
            contourf(u, 'parent', ax, 'linecolor', 'none', 'tag', 'p_beachball');
            plot(49*cos(linspace(0,2*pi)) + 51, 49*sin(linspace(0,2*pi)) + 51, 'k', 'parent', ax)
        end
        
        colormap(ax, redblue(200))
        set(ax, 'tag', tag, 'XColor', 'none', 'YColor', 'none', 'clim', [-1 1])
        
    end
end