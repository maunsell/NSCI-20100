function timeChar = savePlot(axesToSave, folderPath, appString, extString, timeChar)

if nargin < 5 || isempty(timeChar)
  timeChar = timeStamp();
end

folderPath = fullfile(dataRoot(), folderPath);
if ~isfolder(folderPath)
  mkdir(folderPath);
end
filePath = fullfile(folderPath, [appString, '-', timeChar, '.', extString]);

% --- Get on-screen pixel size of the axes we want to save ---
ax = axesToSave;
oldAxUnits = ax.Units;
ax.Units = 'pixels';
axPos = ax.Position;           % [x y w h] in pixels
ax.Units = oldAxUnits;

% ax.Position is only the inner plot box. Tick labels, axis labels and the title
% lie outside it, so size the figure to the plot box plus TightInset plus a margin.
% Measure how far the labels, tick labels and title extend past the plot box, using a
% throwaway copy of the axes in an ordinary hidden figure.
tmpMargin = 200;               % generous room so nothing is clipped while measuring
tmpW = round(axPos(3)) + 2*tmpMargin;
tmpH = round(axPos(4)) + 2*tmpMargin;
tmpFig = figure('Visible','off', 'Units','pixels', 'Color','w', 'Position',[100 100 tmpW tmpH]);
tmpAx = copyobj(ax, tmpFig);
tmpAx.Units = 'pixels';
tmpAx.Position = [tmpMargin tmpMargin axPos(3) axPos(4)];
drawnow;
% TightInset proved unreliable here (too big below the x label, too small above the top
% tick label), so measure what is really drawn: render the copy and find the bounding box
% of the non-white pixels. Insets are how far that box extends past the plot box.
img = print(tmpFig, '-RGBImage', '-r0');
close(tmpFig);
scale = size(img, 2) / tmpW;                   % image pixels per figure pixel
inked = any(img < 250, 3);
cols = find(any(inked, 1));
rows = find(any(inked, 2));
inkLeft   = (cols(1) - 1) / scale;             % figure pixels, from left edge
inkRight  = cols(end) / scale;
inkTop    = tmpH - (rows(1) - 1) / scale;      % figure pixels, from bottom edge
inkBottom = tmpH - rows(end) / scale;
inset = max(0, ceil([tmpMargin - inkLeft, ...
                     tmpMargin - inkBottom, ...
                     inkRight - (tmpMargin + axPos(3)), ...
                     inkTop - (tmpMargin + axPos(4))]));   % [left bottom right top]
pad = 10;                     % pixels (left, right, top)
footerH = 9;                   % height of the provenance footer text (6 pt)
bottomPad = footerH + 3;       % footer sits just below the x-axis label, no extra margin
figW = max(50, round(axPos(3) + inset(1) + inset(3) + 2*pad));
figH = max(50, round(axPos(4) + inset(2) + inset(4) + pad + bottomPad));

% --- Invisible figure sized to match the UIAxes ---
fHandle = figure('Visible','off', ...
  'Units','pixels', ...
  'Position',[100 100 figW figH], ...
  'Color','w');

% --- Find existing visible legend associated with the axes (if any) ---
allLegends = findobj(ancestor(ax, 'figure'), 'Type', 'Legend', 'Visible', 'on');
lgd = [];

for i = 1:numel(allLegends)
  lgd_i = allLegends(i);
  legendAxes = unique(arrayfun(@(h) ancestor(h, 'axes'), lgd_i.PlotChildren));
  if any(legendAxes == ax)
    lgd = lgd_i;
    break;
  end
end

% --- Copy axes (+ legend if present) into the new figure ---
if isempty(lgd)
  axCopy = copyobj(ax, fHandle);
else
  copied = copyobj([ax lgd], fHandle);
  axCopy = copied(1);  % axes is first
end

% --- Make the copied axes fill the figure (with padding) ---
axCopy.Units = 'pixels';
axCopy.Position = [pad + inset(1), bottomPad + inset(2), axPos(3), axPos(4)];

% --- Provenance footer: computer name and file name (which carries the timestamp) ---
tag = sprintf('%s   %s', computerName(), [appString, '-', timeChar, '.', extString]);
annotation(fHandle, 'textbox', 'Units', 'pixels', 'Position', [pad 1 figW-2*pad footerH], ...
  'String', tag, 'Interpreter', 'none', 'EdgeColor', 'none', 'FontSize', 6, ...
  'Color', [0.4 0.4 0.4], 'VerticalAlignment', 'bottom', 'Margin', 0);

% Helpful: make sure background is consistent
try
  axCopy.Color = 'w';
catch
end

drawnow;  % ensure layout is resolved before export

% --- Export settings tuned by extension ---
extLower = lower(extString);

switch extLower
  case {'pdf','eps'}
    exportgraphics(fHandle, filePath, ...
      'ContentType','vector', ...
      'BackgroundColor','white');

  case {'png','tif','tiff','jpg','jpeg'}
    exportgraphics(fHandle, filePath, ...
      'Resolution', 200, ...
      'BackgroundColor','white');

  otherwise
    % Let MATLAB decide defaults for other extensions
    exportgraphics(fHandle, filePath, 'BackgroundColor','white');
end

close(fHandle);
backupFile(filePath);

end

function name = computerName()
% Name of this computer (Mac ComputerName, falling back to hostname); cached.
persistent cached
if isempty(cached)
  [status, out] = system('scutil --get ComputerName');
  if status ~= 0 || isempty(strtrim(out))
    [status, out] = system('hostname -s');
  end
  if status ~= 0 || isempty(strtrim(out))
    out = 'unknown-host';
  end
  cached = strtrim(out);
end
name = cached;
end