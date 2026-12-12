# Improvement ideas

Candidate upgrades, roughly in suggested order. Each should be a separate session
and small commits. "Done when" is a proposal; adjust before starting.

## 1. `Setup/checkLabs.m`: automated environment check
Load each app headlessly and report missing functions, missing toolboxes and
path problems, so breakage is found in one MATLAB run instead of one error at a
time. Claude cannot run MATLAB, so this is the main way to shorten fix cycles.
Status: `checkLabs` exists (project, products, path, duplicates, data folder, and
a heuristic unresolved-function scan via mtree). Run in MATLAB: 0 FAIL, 2 WARN
(`printf` typo and dead `cleanup(app.visStim)` call in `Metrics.mlapp`). Headless app loading deliberately not done.

## 2. MATLAB test modes for each app
A scripted run of each app (stimulus, analysis, save/plot paths) that can be
launched from MATLAB and checked for errors, ideally using the project's own
test support. Pairs with item 1.

## 3. Move app logic out of `.mlapp` files
`.mlapp` files are zipped XML: hard to diff, review or edit outside App
Designer. Moving non-UI logic into plain `.m` files/classes in `00 Common Code`
(as `EOGTaskData` already does) makes it reviewable and easier for future
instructors. Design decision for the owner before starting.

## 4. Review changes to shared code carefully
`00 Common Code` is used by all four labs, so ask for a plan before changes
there and run item 1 afterwards.

## 5. Parallel audits (optional)
Per-lab audits (deprecated functions, hardcoded paths, unused files) can run as
parallel subagents. Faster but costs more tokens; ask first.

## Other open items
- `Setup/checkLabs.m` was added to the project by hand, so
  `Setup/configureLabProject.m` does not yet add it (or put `Setup` on the path).
  Make the script do that so a rebuilt project includes it.
- Verify the LabJack Exodriver install steps on a fresh Mac
  (`Setup/Install_LabJack_OSX.txt` is not re-verified on current macOS).
