#!/bin/bash
# launchLab.sh  Start MATLAB, open the NSCI20100 project, and (optionally) run an app.
# Usage: launchLab.sh [AppName]     e.g.  launchLab.sh ContrastThresholds
# Called by the double-clickable .command files in Launchers/.  With no
# argument it just opens the project.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"          # folder above Setup

# Newest MATLAB installed in /Applications (names sort by release: R2025a < R2025b < R2026a ...)
MATLAB_APP="$(ls -d /Applications/MATLAB_R*.app 2>/dev/null | sort | tail -1)"
if [ -z "$MATLAB_APP" ]; then
  echo "Could not find MATLAB in /Applications."
  read -n 1 -s -r -p "Press any key to close."
  exit 1
fi

CMD="openProject('$ROOT/NSCI20100.prj');"
[ -n "$1" ] && CMD="$CMD $1"

# Run detached so closing this Terminal window does not quit MATLAB.
nohup "$MATLAB_APP/bin/matlab" -r "$CMD" > /dev/null 2>&1 &
