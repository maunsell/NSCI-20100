# NSCI 20100 lab code

MATLAB code for the NSCI 20100 labs (University of Chicago). Four labs and an
oscilloscope tool, each a MATLAB App Designer app, are run from one MATLAB Project.

| Folder | App | Shortcut group |
|---|---|---|
| `01 Contrast Thresholds` | `ContrastThresholds.mlapp` | Labs |
| `02 Saccade RT` | `SaccadeRT.mlapp` | Labs |
| `03 Saccade Metrics` | `Metrics.mlapp` | Labs |
| `04 Stretch Receptor` | `StretchReceptor.mlapp` | Labs |
| `00 Oscilloscope` | `Oscilloscope.mlapp` | Tools |
| `00 Common Code` | shared functions (LabJack, saving, plotting, Export_Fig) | — |

The microscopy half of the course uses off-the-shelf software (Pylon, ImageJ);
see `Setup/Software Setup.docx`.

## Using the labs (students)

1. Start MATLAB.
2. Open the project: `openProject('~/Desktop/NSCI-20100 Code/NSCI20100.prj')`
   (or double-click `NSCI20100.prj` in the Current Folder browser).
3. On the **Project** tab, click a shortcut button under **Labs** or **Tools**.

Opening the project puts every code folder on the MATLAB path. Nothing else
(no `startup.m`) is needed.

### Optional: double-click launchers

`Launchers/` has one `.command` file per app (plus one that only opens the
project). Double-clicking one starts MATLAB, opens the project and launches the
app; a Terminal window flashes up and can be closed. They find the newest
`/Applications/MATLAB_R*.app` and work wherever the folder is. The first time, macOS
may warn about an unidentified developer: right-click the file, choose **Open**.
The shortcut buttons above are the supported route; these are a convenience that
wraps `Setup/launchLab.sh`.

## Setting up a lab computer

1. Install MATLAB (R2025 or later) with the toolboxes listed by
   `requiredProducts.m` (run it from this folder).
2. Copy this folder to the Desktop as `~/Desktop/NSCI-20100 Code`.
   (`00 Common Code/dataRoot.m` saves data under `~/Desktop`.)
3. **Delete any old `startup.m`** (usually `~/Documents/MATLAB/startup.m`). The old
   one calls `restoredefaultpath` and points at the old folders; the project
   replaces it.
4. For the LabJack U6 (electrophysiology labs): install the LabJack Exodriver
   (see `Setup/Install_LabJack_OSX.txt`, partly out of date; the current installer
   is at labjack.com/support/software). Check with `testLabJackU6`.
5. Open the project and click each shortcut once to confirm it launches.

## Maintaining the code (instructors)

- **The project** is `NSCI20100.prj` plus `resources/project/`. Both are committed;
  don't edit `resources/` by hand.
- **Adding a lab or folder:** edit the folder/shortcut lists in
  `Setup/configureLabProject.m` and run it with the project open. It is safe to
  re-run. Folders must not contain their own project (`resources/project`), or
  MATLAB refuses to add them.
- **Recreating the project from scratch** (if it is damaged): delete
  `NSCI20100.prj` and `resources/`, then in MATLAB from this folder run
  `proj = matlab.project.createProject; proj.Name = "NSCI20100"` and
  `run('Setup/configureLabProject.m')`.
- **No compiled apps:** apps run as source inside the project. Compiling was
  rejected because LabJack (`loadlibrary`/`calllib`) and Psychtoolbox don't suit
  it, and compiled apps are harder to debug.
- **Other fixed locations:** besides `dataRoot()`, `backupFile.m` copies data to
  `~/Documents/Repository`, and `deleteOtherTaskFiles.m` moves old task folders to
  `~/.Trash`.
- Design notes on the code are in `Setup/Notes.txt` and `Coding Notes.docx`.
