# Improvement ideas

Candidate upgrades, roughly in suggested order. Each should be a separate session
and small commits. "Done when" is a proposal; adjust before starting.

## 2. MATLAB test modes for each app
A scripted run of each app (stimulus, analysis, save/plot paths) that can be
launched from MATLAB and checked for errors, ideally using the project's own
test support. Pairs with `Setup/checkLabs.m` (item 1, done).

## 3. Move app logic out of `.mlapp` files
`.mlapp` files are zipped XML: hard to diff, review or edit outside App
Designer. Moving non-UI logic into plain `.m` files/classes in `00 Common Code`
(as `EOGTaskData` already does) makes it reviewable and easier for future
instructors. Design decision for the owner before starting.

## 4. Review changes to shared code carefully
`00 Common Code` is used by all four labs, so ask for a plan before changes
there and run `checkLabs` afterwards.

## 5. Update the Metrics and RT stimulus displays
`MetricsStimulus.m` and `RTStimulus.m` (and the RT gap/step axes) were left unchanged
during the plotting clean-up. Likely the same race as the contrast-threshold stimulus
window: `imshow`/`cla` on every frame resets the axes and recreates title/label
objects, which can print "Invalid or deleted object" errors at fast trial rates.
`ctStimuli.m` is the model: create the image objects once in the constructor and
update `CData`/`Visible` per frame. Do this when ready to test those two apps
thoroughly (Metrics and RT on the lab machines, test mode and live).

## Other open items
- `Setup/checkLabs.m` was added to the project by hand, so
  `Setup/configureLabProject.m` does not yet add it (or put `Setup` on the path).
  Make the script do that so a rebuilt project includes it.
