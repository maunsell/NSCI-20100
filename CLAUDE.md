# NSCI 20100 lab code

MATLAB App Designer apps for four labs plus an Oscilloscope tool (U Chicago).
Start with `README.md` (setup and maintenance). The project is `NSCI20100.prj`;
`Setup/configureLabProject.m` rebuilds its folders, paths and shortcuts.

## Decisions already made (don't revisit without asking)
- One MATLAB Project at the repo root. Students open it and click the Project-tab
  shortcut buttons (groups Lab Applications, Testing Mode). No `startup.m`.
- No compiled standalone apps (LabJack `loadlibrary`/`calllib` doesn't
  suit it; harder for future instructors to debug).
- Double-click `.command` launchers were tried and dropped (slow, app exited at once).
- Data location is set only in `00 Common Code/dataRoot.m` (`~/Desktop`).
- Goals: works for the course; easy for future instructors to maintain (the
  owner leaves in 1-2 years).

## Environment
- Lab machines: Macs, MATLAB R2025; owner uses R2026b. Claude cannot run MATLAB:
  say what to run and what was not tested. Never edit `resources/project/` by hand.
- Don't put a folder containing its own `resources/project` inside the project.

## Plotting conventions (learned from "Invalid or deleted object" console errors)
- Create axes labels, titles, text, images and line objects once; afterwards change only
  `String`, `CData` or `XData`/`YData`. Re-calling `xlabel`/`ylabel`/`title`/`text`/`imshow`/`legend`,
  or `cla`/`plot` on an axes with `NextPlot='replace'`, deletes and recreates text objects and races
  with MATLAB's asynchronous label-interaction setup. It also re-calls with `'FontSize'` enlarge labels.
- Rebuild an axes (ticks, labels, `cla`) only when a setting that affects it changes, not per
  sweep/trial; otherwise blank lines (`plotSnippets.clearSnippets`) or reset data. `hold on` before plotting.
- `isgraphics([])` returns empty, not false: don't use it directly in `||`/`&&`; check `numel` first.
- Objects saved to data files must not hold graphics handles (they reload as orphans that still pass
  `isgraphics`). Mark them `Transient` (see `MetricsAmpDur`) or re-point/rebuild on load (see `RTDist`).
- Done: Contrast Thresholds, Oscilloscope, Stretch Receptor, Metrics and RT plots. Not yet:
  `MetricsStimulus.m`, `RTStimulus.m` (see `TODO.md` item 5; `ctStimuli.m` is the model).

## Working style
- Owner codes mainly in Objective-C and MATLAB. Ask short clarifying questions
  before long answers; keep replies concise.
- Small, focused commits, each revertable alone. Commit with
  `--author="Claude <noreply@anthropic.com>"`. Never push without asking.
- Claude may delete stale git lock files (`.git/*.lock`, `.git/objects/maintenance.lock`)
  when a commit is blocked by one. In Cowork, request delete access first
  (`allow_cowork_file_delete`). Delete nothing else without asking.
- Planned upgrades and open items are listed in `TODO.md`.
