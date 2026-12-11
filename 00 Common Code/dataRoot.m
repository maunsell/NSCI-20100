function rootPath = dataRoot()
% dataRoot  Folder under which all lab data are saved (the user's Desktop).
%
% This is the only place the data location is set.  Every save, plot-export,
% backup and cleanup function calls it, so to move the data (e.g. to a shared
% drive) change this one line.  Students find their files on the Desktop.
  rootPath = fullfile(getenv('HOME'), 'Desktop');
end
