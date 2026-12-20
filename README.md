# NSCI 20100 lab code

MATLAB code for the NSCI 20100 labs (University of Chicago). Four labs and an
oscilloscope tool, each a MATLAB App Designer app, are run from one MATLAB Project.

| Folder | App | Shortcut group |
|---|---|---|
| `01 Contrast Thresholds` | `ContrastThresholds.mlapp` | Lab Applications |
| `02 Saccade RT` | `SaccadeRT.mlapp` | Lab Applications |
| `03 Saccade Metrics` | `Metrics.mlapp` | Lab Applications |
| `04 Stretch Receptor` | `StretchReceptor.mlapp` | Lab Applications |
| `00 Oscilloscope` | `Oscilloscope.mlapp` | Lab Applications |
| `00 Common Code` | shared functions (LabJack, saving, plotting, Export_Fig) | — |

The microscopy half of the course uses off-the-shelf software (Pylon, ImageJ);
see `Setup/Software Setup.docx`.

## Using the labs (students)

1. Start MATLAB.
2. Open the project: `openProject('~/Desktop/NSCI-20100 Code/NSCI20100.prj')`
   (or double-click `NSCI20100.prj` in the Current Folder browser).
3. On the **Project** tab, click a shortcut button under **Lab Applications**.

Opening the project puts every code folder on the MATLAB path. Nothing else
(no `startup.m`) is needed.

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
  rejected because LabJack (`loadlibrary`/`calllib`) doesn't suit it, and
  compiled apps are harder to debug.
- **Other fixed locations:** besides `dataRoot()`, `backupFile.m` copies every data
  file to `backupRoot()` (`~/Documents/NSCI20100_Backup`, set only in
  `00 Common Code/backupRoot.m`) so data can be recovered if students forget it or
  empty the Trash/Desktop. `deleteOtherTaskFiles.m` moves old task folders to
  `~/.Trash` (an OS convention, left hardcoded). Lab Macs created before this
  change may still have an old `~/Documents/Repository` folder.
- **Version number:** each app prints `v<yy.DDD>` at launch (e.g. `v26.354`, from
  `00 Common Code/appVersion.m`). It is the year and day of year of the newest `.m` or
  `.mlapp` file in the project, taken from file modification dates, so there is nothing to
  bump. Copying the folder to a lab computer carries the dates (at worst they become the
  copy date). A rig reporting a lower number than the latest distribution is out of date.
- **File names and plot footers:** all saved-file timestamps (`yy-MMM-dd-HHmmss`, with the
  year) come from `00 Common Code/timeStamp.m`; change the format only there. Every
  plot saved by `savePlot.m` carries a small gray footer under the x-axis label with the
  computer name and the file name, e.g. `BSCD332-3   SR-26-Dec-20-164941.png`. It is
  plain text drawn into the image, so it survives pasting into Word and exporting to PDF.
- Design notes on the code are in `Setup/Notes.txt` and `Coding Notes.docx`.
