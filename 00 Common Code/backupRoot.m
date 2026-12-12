function rootPath = backupRoot()
% backupRoot  Folder holding a duplicate of every saved data file.
%
% This is the only place the backup location is set (see backupFile.m).  It is
% deliberately somewhere students won't stumble on it, but that instructors can
% remember: if students forget their data or wipe the Desktop, recover it here.
% The folder layout mirrors dataRoot().
  rootPath = fullfile(getenv('HOME'), 'Documents', 'NSCI20100_Backup');
end
