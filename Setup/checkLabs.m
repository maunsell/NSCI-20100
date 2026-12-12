function allOK = checkLabs
% checkLabs  Check that this computer is ready to run the NSCI 20100 labs.
%
% Run with the NSCI20100 project open:   checkLabs
% Prints PASS / WARN / FAIL for each check and a summary.  Returns true when
% there are no FAILs (WARNs are things to look at, not necessarily problems).
% It does not launch the apps or touch the LabJack, so it is safe to run
% anywhere, with or without hardware.
%
% Checks: the project is open and is the right one; each app file exists, is
% in the project and has a shortcut; every MathWorks product the apps need is
% installed; no stale startup.m or Archive folder is on the path; no function
% name is defined twice on the path; every function an app (and the project
% files it uses) calls can be found (WARN: heuristic, see unresolvedNames); the
% data folder is writable; LabJack driver is present (WARN only).

  % Keep this list in step with configureLabProject.m.
  apps = {'01 Contrast Thresholds', 'ContrastThresholds.mlapp'
          '02 Saccade RT',          'SaccadeRT.mlapp'
          '03 Saccade Metrics',     'Metrics.mlapp'
          '04 Stretch Receptor',    'StretchReceptor.mlapp'
          '00 Oscilloscope',        'Oscilloscope.mlapp'};

  root = fileparts(fileparts(mfilename('fullpath')));
  nFail = 0;
  nWarn = 0;

  %% Project
  proj = [];
  try
    proj = currentProject;
    if strcmp(char(proj.RootFolder), root)
      report('PASS', 'Project NSCI20100 is open');
    else
      report('FAIL', sprintf('Open project is %s, not %s', char(proj.RootFolder), root));
      proj = [];
    end
  catch
    report('FAIL', 'No project open.  Run: openProject(''NSCI20100.prj'')');
  end

  %% Apps: file, project membership, shortcut, required products
  installed = {};
  try
    v = ver;
    installed = {v.Name};
  catch err
    report('WARN', ['Could not list installed products: ' err.message]);
  end
  productsNeeded = {};
  filesScanned = {};
  for a = 1:size(apps, 1)
    rel = fullfile(apps{a, 1}, apps{a, 2});
    file = fullfile(root, rel);
    if ~isfile(file)
      report('FAIL', ['Missing app file: ' rel]);
      continue
    end
    if ~isempty(proj)
      try
        inProject = any(strcmp(char(file), string({proj.Files.Path})));
        hasShortcut = any(strcmp(char(file), string({proj.Shortcuts.File})));
        if ~inProject, report('FAIL', ['Not in project: ' rel]); end
        if ~hasShortcut, report('FAIL', ['No shortcut for: ' rel]); end
        if inProject && hasShortcut, report('PASS', ['Found, in project, has shortcut: ' rel]); end
      catch err
        report('WARN', ['Could not check project membership of ' rel ': ' err.message]);
      end
    end
    try
      [fList, pList] = matlab.codetools.requiredFilesAndProducts(file);
      filesScanned = [filesScanned, {file}, fList]; %#ok<AGROW>
      productsNeeded = [productsNeeded, {pList.Name}]; %#ok<AGROW>
    catch err
      report('WARN', ['Could not analyze dependencies of ' rel ': ' err.message]);
    end
  end
  for p = unique(productsNeeded)
    if any(strcmp(installed, p{1}))
      report('PASS', ['Product installed: ' p{1}]);
    else
      report('FAIL', ['Required product NOT installed: ' p{1}]);
    end
  end

  %% Missing functions
  % Scan the apps and the project files they use for names that are neither
  % variables nor anything MATLAB can find.  Heuristic: may give false WARNs.
  nMissing = 0;
  scanned = unique(filesScanned);
  scanned = scanned(startsWith(scanned, root));
  found = cell(size(scanned));
  allDefined = {};
  for i = 1:numel(scanned)
    try
      [found{i}, defined] = unresolvedNames(scanned{i});
      allDefined = [allDefined; defined(:)]; %#ok<AGROW>
    catch err
      nMissing = nMissing + 1;
      report('WARN', sprintf('Could not scan %s for missing functions: %s', scanned{i}(numel(root)+2:end), err.message));
    end
  end
  % Methods of objects are called as name(obj), so a name defined in any
  % scanned file is accepted everywhere.  These come from MATLAB classes
  % (timers, uitables, ...) or App Designer itself.
  allDefined = [allDefined; {'start'; 'stop'; 'isvalid'; 'addStyle'; 'addChannel'; ...
                'removeChannel'; 'streamConfigure'; 'createCallbackFcn'; ...
                'registerApp'; 'runStartupFcn'; ...
                'Static'; 'Access'; 'Abstract'; 'Constant'; 'Hidden'; 'Sealed'; ...   % class attributes
                'Exodriver'}];                                       % loadlibrary alias in labJackU6
  for i = 1:numel(scanned)
    for m = reshape(setdiff(found{i}, allDefined), 1, [])
      report('WARN', sprintf('%s: ''%s'' is not a function or file on the path', scanned{i}(numel(root)+2:end), m{1}));
      nMissing = nMissing + 1;
    end
  end
  if nMissing == 0
    report('PASS', 'No unresolved function names found in the apps');
  end

  %% Path hygiene
  dirs = strsplit(path, pathsep);
  if any(contains(dirs, [filesep 'Archive']) & startsWith(dirs, root))
    report('WARN', 'An Archive folder is on the path (old code may shadow current code)');
  else
    report('PASS', 'No Archive folders on the path');
  end
  startups = string(which('startup', '-all'));
  startups = startups(~startsWith(startups, root));
  if isempty(startups)
    report('PASS', 'No stray startup.m');
  else
    report('WARN', ['Old startup.m found (delete it; the project replaces it): ' char(startups(1))]);
  end

  %% Duplicate function names inside the project folders
  projDirs = dirs(startsWith(dirs, root));
  dupes = {};
  for d = 1:numel(projDirs)
    for f = dir(fullfile(projDirs{d}, '*.m'))'
      [~, name] = fileparts(f.name);
      if numel(string(which(name, '-all'))) > 1
        dupes{end+1} = name; %#ok<AGROW>
      end
    end
  end
  if isempty(dupes)
    report('PASS', 'No function name is defined twice on the path');
  else
    report('WARN', ['Defined more than once on the path: ' strjoin(unique(dupes), ', ')]);
  end

  %% Data folder
  try
    d = dataRoot();
    [ok, attr] = fileattrib(d);
    if ok && attr.UserWrite
      report('PASS', ['Data folder is writable: ' d]);
    else
      report('FAIL', ['Data folder missing or not writable: ' d]);
    end
  catch err
    report('FAIL', ['dataRoot() failed: ' err.message]);
  end

  %% Hardware / third-party (WARN only)
  if isempty(dir('/usr/local/lib/liblabjackusb*'))
    report('WARN', 'LabJack Exodriver not found in /usr/local/lib (needed for hardware labs; see Setup/Install_LabJack_OSX.txt)');
  else
    report('PASS', 'LabJack Exodriver found');
  end

  %% Summary
  fprintf('\n%d FAIL, %d WARN\n', nFail, nWarn);
  allOK = (nFail == 0);

  function report(level, msg)
    fprintf('%-5s %s\n', level, msg);
    if strcmp(level, 'FAIL'), nFail = nFail + 1; end
    if strcmp(level, 'WARN'), nWarn = nWarn + 1; end
  end
end

function [names, defined] = unresolvedNames(file)
% Names used in FILE that exist neither as a variable/argument nor as a
% function, class or file MATLAB can find.  Uses mtree; approximate.
  [~, ~, ext] = fileparts(file);
  if strcmp(ext, '.mlapp')
    code = matlab.internal.getCode(file);   % undocumented; errors become a WARN
  else
    code = fileread(file);
  end
  T = mtree(code);
  used = unique(strs(mtfind(T, 'Kind', 'ID')));
  % mtree navigation methods (Left, Ins, Arg, ...) accept only one node at a
  % time, so visit the nodes of each kind singly.
  known = cell(0, 1);
  for k = {'PROPERTIES', 'EVENTS', 'ENUMERATION', 'GLOBAL', 'PERSISTENT'}
    for n = each(ofKind(T, k{1}))
      known = [known; strs(mtfind(Tree(n{1}), 'Kind', 'ID'))]; %#ok<AGROW>
    end
  end
  for n = each(ofKind(T, 'EQUALS'))
    known = [known; strs(mtfind(Tree(Left(n{1})), 'Kind', 'ID'))]; %#ok<AGROW>
  end
  for n = each(ofKind(T, 'FUNCTION'))
    known = [known; strs(Fname(n{1})); strs(mtfind(List(Ins(n{1})), 'Kind', 'ID')); ...
             strs(mtfind(List(Outs(n{1})), 'Kind', 'ID'))]; %#ok<AGROW>
  end
  for n = each(ofKind(T, 'ANON'))
    known = [known; strs(mtfind(List(Left(n{1})), 'Kind', 'ID'))]; %#ok<AGROW>
  end
  for n = each(ofKind(T, 'FOR'))
    known = [known; strs(mtfind(Index(n{1}), 'Kind', 'ID'))]; %#ok<AGROW>
  end
  for n = each(ofKind(T, 'CATCH'))
    known = [known; strs(Arg(n{1}))]; %#ok<AGROW>
  end
  % Text-based backup for what the tree walk misses (kind names differ by release).
  [textKnown, defined] = textNames(code);
  known = [known; textKnown];
  cand = setdiff(used, known);   % cellstr
  names = {};
  for n = cand(:)'
    if exist(n{1}) == 0 %#ok<EXIST>
      names{end+1} = n{1}; %#ok<AGROW>
    end
  end
end

function c = strs(node)
% Names of an mtree node set as a column cellstr (empty-safe).
  if isnull(node), c = cell(0, 1); else, c = cellstr(strings(node)); c = c(:); end
end

function c = each(nodes)
% The nodes of an mtree set as a 1xN cell of single nodes (empty-safe).
  c = {};
  if ~isa(nodes, 'mtree') || isnull(nodes), return; end
  for i = indices(nodes)
    c{end+1} = select(nodes, i); %#ok<AGROW>
  end
end

function nodes = ofKind(T, kind)
% Nodes of the given mtree kind; an empty set if this MATLAB has no such kind
% (kind names differ between releases).
  try
    nodes = mtfind(T, 'Kind', kind);
  catch
    nodes = [];   % each() treats this as no nodes
  end
end

function [vars, funs] = textNames(code)
% Names that are variables, arguments, properties or locally defined functions,
% found by pattern matching on the code (comments removed).  Over-inclusive.
  code = regexprep(code, '%[^\n]*', '');
  vars = {};  funs = {};
  vars = [vars, patternWords(code, '(\w+)\s*(?:\([^)=]*\))?\s*=(?!=)')];       % x = ..., x(i) = ...
  vars = [vars, patternWords(code, '\[([^\]=]*)\]\s*=(?!=)')];                  % [a, b] = ...
  vars = [vars, patternWords(code, 'catch\s+(\w+)')];
  vars = [vars, patternWords(code, 'for\s*\(?\s*(\w+)\s*=')];
  vars = [vars, patternWords(code, '@\(([^)]*)\)')];                              % anonymous args
  vars = [vars, patternWords(code, 'function\s+[^\n(]*\(([^)]*)\)')];            % function args
  vars = [vars, patternWords(code, 'function\s+\[?([^\n=]*?)\]?\s*=')];         % function outputs
  vars = [vars, {'private', 'public', 'protected', 'immutable'}];
  for blk = regexp(code, '(?ms)^\s*properties\b[^\n]*\n(.*?)^\s*end', 'tokens')
    vars = [vars, regexp(blk{1}{1}, '(?m)^\s*([A-Za-z]\w*)', 'tokens', 'once')]; %#ok<AGROW>
  end
  funs = [patternWords(code, 'function\s+(\w+)\s*[(\n]'), ...      % function name(args)
          patternWords(code, 'function\s+[^\n=]*=\s*(\w+)')];     % function out = name(args)
  vars = [vars(:); funs(:)];
  vars = vars(~cellfun(@isempty, vars));
  vars = cellfun(@(c) char(c), vars, 'UniformOutput', false);
  funs = funs(:);
end

function w = patternWords(code, pat)
% All identifier-like words found in the first capture group of PAT, as a 1xN cellstr.
  w = {};
  tk = regexp(code, pat, 'tokens');
  for i = 1:numel(tk)
    w = [w, regexp(tk{i}{1}, '[A-Za-z]\w*', 'match')]; %#ok<AGROW>
  end
end
