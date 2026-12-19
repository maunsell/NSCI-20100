classdef MetricsAmpDur < handle
  % MetricsAmpDur Handle saccade-duration data for EOG
  %   Accumulates and plots amplitude-duration relationships

  properties
    accFit
    ampLabels
    lastN
    n
    reactTimesMS
    speedFit
  end

  % Graphics handles must be Transient: this object is saved to the data files, and a saved graphics
  % object loads back as an orphan (no parent axes) that still looks valid, so plots would update the
  % orphan instead of the real axes.
  properties (Transient)
    boxHandles = []           % graphics objects made by the last boxplot call (deleted before the next)
    fitAccLine                % constant-acceleration fit line (persistent; updated in place)
    fitLegend                 % legend for the two fit lines (persistent; shown only when fits exist)
    fitSpeedLine              % constant-speed fit line
  end

  methods
    function obj = MetricsAmpDur(app)
      %% Object Initialization %%
      obj = obj@handle();

      %% Post Initialization %%
      obj.reactTimesMS = zeros(10000, app.numOffsets);   % preallocate generous buffer
      obj.n = zeros(1, app.numOffsets);
      obj.lastN = 0;

      % Use NaN sentinels rather than -1
      obj.accFit = NaN;
      obj.speedFit = NaN;

      obj.ampLabels = cell(1, app.numOffsets);
      for i = 1:app.numOffsets
        obj.ampLabels{i} = sprintf('%.0f', app.offsetsDeg(i));
      end

      initializeAxes(obj, app);
      doTitle(obj, app);
    end

    %% addAmpDur
    function blockDone = addAmpDur(obj, app, sIndex, eIndex)
      if sIndex > 0 && eIndex > 0
        obj.n(app.offsetIndex) = obj.n(app.offsetIndex) + 1;
        obj.reactTimesMS(obj.n(app.offsetIndex), app.offsetIndex) = ...
          (eIndex - sIndex) / app.lbj.SampleRateHz * 1000.0;
      end

      minN = min(obj.n);
      blockDone = minN > obj.lastN;
      if blockDone
        obj.lastN = minN;
      end
    end

    %% clearAll
    function clearAll(obj, app)
      obj.n = zeros(1, app.numOffsets);
      obj.lastN = 0;
      obj.accFit = NaN;
      obj.speedFit = NaN;

      cla(app.ampDurAxes);                      % user-initiated, so a full rebuild here is fine
      xlim(app.ampDurAxes, [0 1]);
      ylim(app.ampDurAxes, [0 1]);

      initializeAxes(obj, app);
      doTitle(obj, app);
      makeFitObjects(obj, app);
    end

    %% initializeAxes
    function initializeAxes(~, app)
      % Create the labels with their font size only the first time.  Calling xlabel/ylabel with 'FontSize'
      % again later makes the labels larger than the ones created at startup, so afterwards change only the text.
      ax = app.ampDurAxes;
      if isempty(ax.XLabel.String)
        xlabel(ax, 'Saccade Amplitude (deg)', 'FontSize', 14);
        ylabel(ax, 'Saccade Duration (ms)', 'FontSize', 14);
      else
        ax.XLabel.String = 'Saccade Amplitude (deg)';
        ax.YLabel.String = 'Saccade Duration (ms)';
      end
    end

    %% doTitle
    function doTitle(~, app)
      titleString = sprintf('Duration v. Amplitude (n≥%d)', app.blocksDone);
      if isempty(app.ampDurAxes.Title.String)
        title(app.ampDurAxes, titleString, 'FontSize', 12, 'FontWeight', 'Bold');  % first time: create it
      elseif ~strcmp(app.ampDurAxes.Title.String, titleString)
        app.ampDurAxes.Title.String = titleString;                                 % later: just change the text
      end
    end

    %% plotAmpDur
    function plotAmpDur(obj, app)
      if obj.lastN <= 2          % need enough data for a boxplot
        return;
      end

      plotData = obj.reactTimesMS(1:obj.lastN, :);
      app.medians = median(plotData);
      quartiles = prctile(plotData, [25 75]);
      [maxQ, indexMax] = max(max(quartiles));

      % Update in place rather than rebuilding the axes (cla + labels + title + legend) on every plot.
      % Rebuilding deletes and recreates axes text objects, which can race with MATLAB's asynchronous
      % label-interaction setup ("Invalid or deleted object" errors).  Only the old boxplot objects
      % are deleted; the labels, title, fit lines and legend persist and are updated.
      ax = app.ampDurAxes;
      if ~haveFitObjects(obj)
        % First plot for this object (startup, or a data load that replaced app.ampDur).  Anything already in
        % the axes belongs to a previous object, so clear it.  cla leaves the labels and title alone.
        cla(ax);
        makeFitObjects(obj, app);
      end
      delete(obj.boxHandles(isgraphics(obj.boxHandles)));
      before = ax.Children;
      boxplot(ax, plotData, ...
        'Labels', obj.ampLabels, ...
        'Notch', 'on', ...
        'Whisker', 0, ...
        'Positions', app.offsetsDeg, ...
        'Symbol', '');
      after = ax.Children;
      if haveFitObjects(obj)
        newHandles = after(~isIn(obj, after, before));    % what boxplot just made
      else                                                % boxplot reset the axes and took our fit lines with it
        newHandles = after;
      end
      if ~haveFitObjects(obj)
        makeFitObjects(obj, app);                         % (this also sets hold on again)
      end
      obj.boxHandles = newHandles;                        % remember them so we can delete them next time
      % Self-heal in case boxplot reset the axes (it should not while hold is on)
      if ~strcmp(ax.XLabel.String, 'Saccade Amplitude (deg)')
        initializeAxes(obj, app);
      end
      % Keep the fit lines in front of the boxes.  Cosmetic only, so never let it stop the plot.
      try
        kids = ax.Children;                               % use the current list so it is a true permutation
        isFit = isIn(obj, kids, [obj.fitSpeedLine, obj.fitAccLine]);
        ax.Children = [kids(isFit); kids(~isFit)];
      catch
      end

      % Preserve boxplot-generated x-limits, but set y-limits explicitly
      xL = xlim(app.ampDurAxes);
      yMax = app.medians(indexMax) + 2.0 * (maxQ - app.medians(indexMax));
      if ~isfinite(yMax) || yMax <= 0
        yMax = 1;
      end
      xlim(app.ampDurAxes, xL);
      ylim(app.ampDurAxes, [0 yMax]);

      plotFits(obj, app);
      doTitle(obj, app);
    end

    %% plotFits -- add fit functions to the amplitude/duration plot
    function plotFits(obj, app)
      if ~haveFitObjects(obj)
        makeFitObjects(obj, app);
      end
      if isnan(obj.accFit) || isnan(obj.speedFit)         % no fits yet: hide the lines and legend
        set([obj.fitSpeedLine, obj.fitAccLine], 'XData', NaN, 'YData', NaN);
        obj.fitLegend.Visible = 'off';
        return;
      end

      posX = 0:max(app.offsetsDeg);
      negX = min(app.offsetsDeg):0;

      % Constant-speed fit
      posY = polyval([1000.0 / obj.speedFit, 0], posX);
      negY = -polyval([1000.0 / obj.speedFit, 0], negX);
      set(obj.fitSpeedLine, 'XData', [negX, posX], 'YData', [negY, posY]);

      % Constant-acceleration fit
      posY = sqrt(polyval([4.0 / (obj.accFit / 1000000), 0], posX));
      negY = sqrt(-polyval([4.0 / (obj.accFit / 1000000), 0], negX));
      set(obj.fitAccLine, 'XData', [negX, posX], 'YData', [negY, posY]);

      obj.fitLegend.Visible = 'on';
    end

    %% isIn -- elementwise test of which handles in list are also in set (works for mixed graphics classes)
    function tf = isIn(~, list, set)
      tf = false(size(list));
      for i = 1:numel(list)
        tf(i) = any(list(i) == set(:));
      end
    end

    %% haveFitObjects -- true if the fit lines and legend exist (isgraphics([]) is empty, not false, so test size first)
    function have = haveFitObjects(obj)
      h = [obj.fitSpeedLine, obj.fitAccLine, obj.fitLegend];
      have = numel(h) == 3 && all(isgraphics(h));
      if have                                             % orphans (no parent) come from data files saved by older versions
        have = ~any(arrayfun(@(x) isempty(x.Parent), h));
      end
    end

    %% makeFitObjects -- create the (initially empty) fit lines and legend once, after the axes are cleared
    function makeFitObjects(obj, app)
      ax = app.ampDurAxes;
      hold(ax, 'on');                                     % stays on: keeps boxplot/plot from resetting the axes
      obj.boxHandles = [];
      obj.fitSpeedLine = plot(ax, NaN, NaN, ':r');
      obj.fitAccLine = plot(ax, NaN, NaN, ':b');
      obj.fitLegend = legend(ax, [obj.fitSpeedLine, obj.fitAccLine], {'const. speed', 'const. accel.'}, ...
        'Location', 'north', 'Box', 'off', 'AutoUpdate', 'off');
      obj.fitLegend.Visible = 'off';
    end

    %% writeAmpDurData
    % return a cell array suitable for creating an Excel spreadsheet
    % reporting the ampDur statistics
    function writeAmpDurData(obj, app, timeString)
      if min(obj.n) < 3
        return;
      end

      if nargin < 3
        timeString = string(datetime('now', 'Format', 'MMM-dd-HHmmss'));
      end

      c = cell(app.numOffsets + 1, 7);
      [c{1, :}] = deal('Samples', 'Step (deg)', 'Amp. (deg)', ...
        'Dur. Median (ms)', 'Dur. Median 95% CI (ms)', ...
        '25th Percentile Dur.', '75th Percentile Dur.');

      for offset = 1:app.numOffsets
        sortRT = sort(obj.reactTimesMS(1:obj.n(offset), offset));
        percentiles = prctile(sortRT, [50, 25, 75]);

        stat = 1.96 * sqrt(obj.n(offset)) * 0.5;
        indices = ceil(0.5 * obj.n(offset) + [-stat, stat]);
        indices(indices < 1) = 1;
        indices(indices > length(sortRT)) = length(sortRT);

        c{offset + 1, 1} = app.blocksDone;
        c{offset + 1, 2} = app.offsetsDeg(offset);
        c{offset + 1, 3} = abs(app.offsetsDeg(offset));
        c{offset + 1, 4} = percentiles(1);
        c{offset + 1, 5} = sprintf('%.1f-%.1f', sortRT(indices));
        c{offset + 1, 6} = percentiles(2);
        c{offset + 1, 7} = percentiles(3);
      end

      fPath = [dataRoot(), '/MData/AmpDur'];
      if ~isfolder(fPath)
        mkdir(fPath);
      end

      filePath = fullfile(fPath, ['MT-', timeString, '.xlsx']);
      writecell(c, filePath, 'writeMode', 'replacefile', 'autoFitWidth', 1);
      backupFile(filePath);     % save backup in repository directory
    end
  end
end