function ctSaveLinearFit(app, folderPath, appString, extString, timeChar)
% Save the linear regression plot without changing what the student sees.
% Skips the save if no fit is available. If the fit figure is not already on
% screen it is built invisibly and deleted afterward; if it is on screen it is
% refreshed in place.

if min(app.blocksFit) == 0                    % no regression available
  return;
end
fig = findall(groot, 'Type', 'figure', 'Number', 10);
wasOpen = ~isempty(fig) && strcmp(fig.Visible, 'on');
ax = ctLinearFits(app, ~wasOpen);             % hidden unless already open
fig = ancestor(ax, 'figure');
savePlot(ax, folderPath, appString, extString, timeChar);
if ~wasOpen
  close(fig);
end
end
