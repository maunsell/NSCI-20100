function createLabProject
% createLabProject  Build the NSCI 20100 MATLAB Project (run once).
%
% Creates NSCI20100.prj in the top-level code folder, puts every code folder
% on the project path, and adds shortcut buttons for each lab app.  Normally
% you only need this if the project files are lost or you add a new lab.
% To use the labs, just open the project:  openProject('NSCI20100.prj')
%
% Requires MATLAB R2019b or later.  Run from anywhere; the folder is found
% relative to this file.

  root = fileparts(fileparts(mfilename('fullpath')));    % folder above Setup
  if isfile(fullfile(root, 'NSCI20100.prj'))
    error('createLabProject:exists', ...
      'NSCI20100.prj already exists.  Delete it and resources/project first to rebuild.');
  end

  % The createProject signature varies between releases, so try each form in
  % turn and report every failure if none works.  Strings, not char vectors,
  % since some forms reject char.
  forms = {
    @() matlab.project.createProject('Folder', string(root), 'Name', "NSCI20100")
    @() matlab.project.createProject("NSCI20100", string(root))
    @() matlab.project.createProject(string(root), "NSCI20100")
    @() matlab.project.createProject(string(root))
    };
  proj = [];
  msgs = strings(0, 1);
  for f = 1:numel(forms)
    try
      proj = forms{f}();
      break
    catch err
      msgs(end+1, 1) = sprintf('form %d: %s', f, err.message); %#ok<AGROW>
    end
  end
  if isempty(proj)
    error('createLabProject:create', 'createProject failed:\n%s', strjoin(msgs, newline));
  end
  % The last form names the file blank_project.prj; rename it by hand if so.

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

  % Shortcut buttons on the Project tab: {group, unused, file}
  apps = {
    'Labs'  '01 Contrast Thresholds'  fullfile('01 Contrast Thresholds', 'ContrastThresholds.mlapp')
    'Labs'  '02 Saccade RT'           fullfile('02 Saccade RT', 'SaccadeRT.mlapp')
    'Labs'  '03 Saccade Metrics'      fullfile('03 Saccade Metrics', 'Metrics.mlapp')
    'Labs'  '04 Stretch Receptor'     fullfile('04 Stretch Receptor', 'StretchReceptor.mlapp')
    'Tools' 'Oscilloscope'            fullfile('00 Oscilloscope', 'Oscilloscope.mlapp')
    };
  for a = 1:size(apps, 1)
    file = fullfile(root, apps{a, 3});
    addShortcut(proj, file);
    addShortcutToGroup(proj, file, apps{a, 1});    % button is labelled with the file name
  end

  fprintf('Created project "%s" in %s\n', proj.Name, root);
end
