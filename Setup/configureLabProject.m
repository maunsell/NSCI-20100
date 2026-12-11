function configureLabProject
% configureLabProject  Set up the paths and shortcuts of the NSCI 20100 Project.
%
% NSCI20100.prj lives in the top-level code folder.  It was created once with
%   cd <top-level folder>;  proj = matlab.project.createProject;
%   proj.Name = "NSCI20100"
% This script (re)builds everything else: it puts every code folder on the
% project path and adds a shortcut button for each lab app.  You only need it
% if the project is damaged or you add a lab.  Students just open the project:
%   openProject('NSCI20100.prj')
%
% Run from anywhere; the folder is found relative to this file.

  root = fileparts(fileparts(mfilename('fullpath')));    % folder above Setup
  try
    proj = currentProject;
  catch
    proj = openProject(fullfile(root, 'NSCI20100.prj'));
  end
  if ~strcmp(char(proj.RootFolder), root)
    error('configureLabProject:wrongProject', ...
      'The loaded project is in %s, not %s.', char(proj.RootFolder), root);
  end


  % Folders on the path.  Common Code includes subfolders (e.g. Export_Fig),
  % but not the Archive folders.
  commonRoot = fullfile(root, '00 Common Code');
  commonDirs = strsplit(genpath(commonRoot), pathsep);
  commonDirs = commonDirs(~cellfun(@isempty, commonDirs) & ...
                          ~contains(commonDirs, 'Archive'));
  labDirs = {'00 Oscilloscope', '01 Contrast Thresholds', '02 Saccade RT', ...
             '03 Saccade Metrics', '04 Stretch Receptor'};
  pathDirs = [commonDirs, fullfile(root, labDirs)];

  % A folder must be in the project before it can go on the project path.
  % Add each one (with its files); this also pulls in their subfolders.
  for d = 1:length(pathDirs)
    addFolderIncludingChildFiles(proj, pathDirs{d});
  end
  for d = 1:length(pathDirs)
    addPath(proj, pathDirs{d});
  end

  % Shortcut buttons on the Project tab: {group, file}.  Safe to re-run:
  % a shortcut that already exists is not added again.
  apps = {
    'Labs'  fullfile('01 Contrast Thresholds', 'ContrastThresholds.mlapp')
    'Labs'  fullfile('02 Saccade RT', 'SaccadeRT.mlapp')
    'Labs'  fullfile('03 Saccade Metrics', 'Metrics.mlapp')
    'Labs'  fullfile('04 Stretch Receptor', 'StretchReceptor.mlapp')
    'Tools' fullfile('00 Oscilloscope', 'Oscilloscope.mlapp')
    };
  for a = 1:size(apps, 1)
    file = fullfile(root, apps{a, 2});
    sc = [];
    for s = proj.Shortcuts(:)'
      if strcmp(char(s.File), file), sc = s; end
    end
    if isempty(sc)
      sc = addShortcut(proj, file);
    end
    % Group the button.  The call for this differs between releases.
    try
      addShortcutToGroup(proj, sc, apps{a, 1});
    catch err
      warning('configureLabProject:group', ...
        'Could not put %s in group "%s": %s', apps{a, 2}, apps{a, 1}, err.message);
    end
  end

  fprintf('Configured project "%s" in %s\n', proj.Name, root);
end
