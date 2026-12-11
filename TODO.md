# Improvement ideas

Candidate upgrades, roughly in suggested order. Each should be a separate session
and small commits. "Done when" is a proposal; adjust before starting.

## 1. `Setup/checkLabs.m`: automated environment check
Load each app headlessly and report missing functions, missing toolboxes and
path problems, so breakage is found in one MATLAB run instead of one error at a
time. Claude cannot run MATLAB, so this is the main way to shorten fix cycles.
Done when: one command prints pass/fail per app and lists required products
(can reuse the idea in `requiredProducts.m`).

## 2. Remove the requirement for an attached LabJack
Let each lab run without the U6 present (simulated or recorded input), so the
code can be developed, demonstrated and checked on any Mac.
Related existing files: `00 Common Code/labJackU6.m`, `setupLabJack.m`,
`testLabJackU6.m`, `confirmTestMode.m`.

## 3. Make test mode work from the project shortcuts
Test mode should be selectable (or automatic when no hardware is found) when an
app is started from its shortcut button, not only by editing code or calling
the app a special way.

## 4. MATLAB test modes for each app
A scripted run of each app (stimulus, analysis, save/plot paths) that can be
launched from MATLAB and checked for errors, ideally using the project's own
test support. Pairs with items 1-3.

## 5. Move app logic out of `.mlapp` files
`.mlapp` files are zipped XML: hard to diff, review or edit outside App
Designer. Moving non-UI logic into plain `.m` files/classes in `00 Common Code`
(as `EOGTaskData` already does) makes it reviewable and easier for future
instructors. Design decision for the owner before starting.

## 6. Review changes to shared code carefully
`00 Common Code` is used by all four labs, so ask for a plan before changes
there and run item 1 afterwards.

## 7. Parallel audits (optional)
Per-lab audits (deprecated functions, hardcoded paths, unused files) can run as
parallel subagents. Faster but costs more tokens; ask first.

## 8. Audit for Psychtoolbox and for deprecated / unused code
`checkLabs` warns that Psychtoolbox is not installed, and it is not clear any app
uses it. A quick text scan of the `.m` files found Psychtoolbox calls only in
comments (`ctStimuli.m`, `testStimuli.m`) plus `PsychDefaultSetup` in
`01 Contrast Thresholds/testStimuli.m`; the `.mlapp` files were not reliably
scanned. Resolve this: decide whether Psychtoolbox is needed at all, then drop the
`checkLabs` warning and the README/CLAUDE.md mentions if it is not.
Same pass: find deprecated, unused or dead scripts (`testStimuli.m`, `labJackU3.m`,
helper scripts nothing calls, stale demos) and move them to an `Archive` folder or
delete them. Use MATLAB's dependency analysis from the five app entry points to
list which files are actually reachable; everything else is a candidate.

## Other open items
- `Setup/checkLabs.m` was added to the project by hand, so
  `Setup/configureLabProject.m` does not yet add it (or put `Setup` on the path).
  Make the script do that so a rebuilt project includes it.
- Verify the LabJack Exodriver install steps on a fresh Mac
  (`Setup/Install_LabJack_OSX.txt` is not re-verified on current macOS).
- Decide whether `backupFile.m` (`~/Documents/Repository`) and
  `deleteOtherTaskFiles.m` (`~/.Trash`) locations should stay hardcoded.
