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
             '03 Saccade Metrics', '04 Stretch Receptor', '00 Test Launchers'};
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
    'Lab Applications' fullfile('01 Contrast Thresholds', 'ContrastThresholds.mlapp')
    'Lab Applications' fullfile('02 Saccade RT', 'SaccadeRT.mlapp')
    'Lab Applications' fullfile('03 Saccade Metrics', 'Metrics.mlapp')
    'Lab Applications' fullfile('04 Stretch Receptor', 'StretchReceptor.mlapp')
    'Lab Applications' fullfile('00 Oscilloscope', 'Oscilloscope.mlapp')
    % Scripts that start each app with the 'test' argument (instructor use).
    'Testing Mode' fullfile('00 Test Launchers', 'launchTestContrastThresholds.m')
    'Testing Mode' fullfile('00 Test Launchers', 'launchTestSaccadeRT.m')
    'Testing Mode' fullfile('00 Test Launchers', 'launchTestMetrics.m')
    'Testing Mode' fullfile('00 Test Launchers', 'launchTestStretchReceptor.m')
    'Testing Mode' fullfile('00 Test Launchers', 'launchTestOscilloscope.m')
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
    sc.Group = apps{a, 1};    % puts the button in its Lab Applications / Testing Mode group
  end

  % Custom icon + Dock entry for NSCI20100.prj (cd so the function is found)
  oldDir = cd(fullfile(root, 'Setup'));
  restoreDir = onCleanup(@() cd(oldDir));
  installDockShortcut;
  clear restoreDir;

  fprintf('Configured project "%s" in %s\n', proj.Name, root);
end
