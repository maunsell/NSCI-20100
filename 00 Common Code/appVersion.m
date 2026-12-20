function versionChar = appVersion()
% appVersion  Version of the lab code as 'yy.DDD' (year, day of year) of the newest
% .m or .mlapp file anywhere in the project folder, e.g. '26.354' for Dec 20, 2026.
%
% There is nothing to bump: the number comes from file modification dates, which
% survive copying the folder to the lab machines (at worst they become the copy date).
% A rig reporting a lower number than the latest distribution is out of date.

persistent cached
if isempty(cached)
  projectRoot = fileparts(fileparts(mfilename('fullpath')));   % parent of '00 Common Code'
  files = [dir(fullfile(projectRoot, '**', '*.m')); dir(fullfile(projectRoot, '**', '*.mlapp'))];
  if isempty(files)
    cached = 'unknown';
  else
    newest = datetime(max([files.datenum]), 'ConvertFrom', 'datenum');
    cached = sprintf('%02d.%03d', mod(year(newest), 100), day(newest, 'dayofyear'));
  end
end
versionChar = cached;
end
