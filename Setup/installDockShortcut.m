function installDockShortcut
% installDockShortcut  Give NSCI20100.prj a custom icon and add it to the Dock.
%
% Run once per lab machine (configureLabProject calls it).  Safe to re-run:
% the Dock entry is not duplicated.  Per-user, no admin rights needed.
%
% The icon is stored in the file's extended attributes, so it is lost if the
% .prj is copied or re-cloned; re-run this after that.
%
% One manual step (not done here): associate .prj files with MATLAB
% (Finder > Get Info on the .prj > Open with > MATLAB > Change All...).
% Without it, double-clicking the Dock icon does nothing.

  if ~ismac, return; end
  root = fileparts(fileparts(mfilename('fullpath')));
  prj  = fullfile(root, 'NSCI20100.prj');
  icon = fullfile(root, 'Setup', 'NSCI20100Icon.png');

  % Custom icon (JavaScript for Automation calls NSWorkspace setIcon:forFile:).
  js = ['function run(a){ObjC.import("AppKit");' ...
        'var i=$.NSImage.alloc.initWithContentsOfFile(a[0]);' ...
        'return $.NSWorkspace.sharedWorkspace.setIconForFileOptions(i,a[1],0);}'];
  [status, out] = system(sprintf('osascript -l JavaScript -e ''%s'' "%s" "%s"', js, icon, prj));
  if status ~= 0 || ~contains(out, 'true')
    warning('installDockShortcut:icon', 'Could not set the icon: %s', strtrim(out));
  end

  % Dock entry (right-hand side, with documents and folders).
  [~, current] = system('defaults read com.apple.dock persistent-others');
  if contains(current, 'NSCI20100.prj')
    fprintf('NSCI20100.prj is already in the Dock.\n');
    return
  end
  url = ['file://' strrep(prj, ' ', '%20')];
  tile = ['<dict><key>tile-data</key><dict><key>file-data</key><dict>' ...
          '<key>_CFURLString</key><string>' url '</string>' ...
          '<key>_CFURLStringType</key><integer>15</integer></dict></dict>' ...
          '<key>tile-type</key><string>file-tile</string></dict>'];
  system(sprintf('defaults write com.apple.dock persistent-others -array-add ''%s''', tile));
  system('killall Dock');    % the Dock restarts itself and shows the new entry
  fprintf('Added NSCI20100.prj to the Dock.\n');
end
