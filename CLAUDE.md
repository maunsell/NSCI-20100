# NSCI 20100 lab code

MATLAB App Designer apps for four labs plus an Oscilloscope tool (U Chicago).
Start with `README.md` (setup and maintenance). The project is `NSCI20100.prj`;
`Setup/configureLabProject.m` rebuilds its folders, paths and shortcuts.

## Decisions already made (don't revisit without asking)
- One MATLAB Project at the repo root. Students open it and click the Project-tab
  shortcut buttons (groups Lab Applications, Testing Mode). No `startup.m`.
- No compiled standalone apps (LabJack `loadlibrary`/`calllib` and Psychtoolbox
  don't suit it; harder for future instructors to debug).
- Double-click `.command` launchers were tried and dropped (slow, app exited at once).
- Data location is set only in `00 Common Code/dataRoot.m` (`~/Desktop`).
- Goals: works for the course; easy for future instructors to maintain (the
  owner leaves in 1-2 years).

## Environment
- Lab machines: Macs, MATLAB R2025; owner uses R2026b. Claude cannot run MATLAB:
  say what to run and what was not tested. Never edit `resources/project/` by hand.
- Don't put a folder containing its own `resources/project` inside the project.

## Working style
- Owner codes mainly in Objective-C and MATLAB. Ask short clarifying questions
  before long answers; keep replies concise.
- Small, focused commits, each revertable alone. Commit with
  `--author="Claude <noreply@anthropic.com>"`. Never push without asking.
- Planned upgrades and open items are listed in `TODO.md`.
