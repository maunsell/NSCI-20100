function backupFile(filePath)
% backupFile  Copy a saved data file to the same relative place under backupRoot().
%
% Uses mkdir/copyfile (not the shell), so paths containing spaces are fine.
% A failed backup warns but never stops the app.

  repFilePath = strrep(filePath, dataRoot(), backupRoot());
  repFolder = fileparts(repFilePath);
  if ~isfolder(repFolder)
    [ok, msg] = mkdir(repFolder);
    if ~ok
      warning('backupFile:mkdir', 'Could not create backup folder "%s": %s', repFolder, msg);
      return;
    end
  end
  [ok, msg] = copyfile(filePath, repFilePath);
  if ~ok
    warning('backupFile:copy', 'Could not back up "%s": %s', filePath, msg);
  end
end
