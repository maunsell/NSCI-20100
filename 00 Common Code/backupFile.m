function backupFile(filePath)

  repFilePath = strrep(filePath, dataRoot(), backupRoot());
  system(sprintf('mkdir -p $(dirname %s)', repFilePath));
  system(sprintf('cp %s %s', filePath, repFilePath'));
end