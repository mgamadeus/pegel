#!/bin/bash
# Puts Pegel into /Applications in place of the running one.
#   scripts/install-local.sh              builds for this Mac and installs that
#   scripts/install-local.sh <Pegel.app>  installs this bundle, e.g. the notarised one from scripts/release.sh
#   … --login-item                        also switches "start at login" on
# Only one Pegel.app may exist: the bundle in build/ is removed afterwards.
set -euo pipefail
cd "$(dirname "$0")/.."
source="" login=""
for argument in "$@"; do case "$argument" in --login-item) login=1 ;; *) source="$argument" ;; esac; done
[ -n "$source" ] || { scripts/build-app.sh; source="build/app.noindex/Pegel.app"; }
codesign --verify --deep --strict "$source"
if pgrep -f "Pegel.app/Contents/MacOS/cliairplay" >/dev/null; then
    echo "Pegel is sending to AirPlay speakers right now; installing ends that."
fi
# Only the app itself: test instances carry arguments and do not match.
for pid in $(pgrep -f "Pegel.app/Contents/MacOS/Pegel$" || true); do kill "$pid"; done
sleep 1.5
rm -rf /Applications/Pegel.app
ditto "$source" /Applications/Pegel.app
rm -rf build/app.noindex/Pegel.app
[ -z "$login" ] || /Applications/Pegel.app/Contents/MacOS/Pegel --login-item on
open /Applications/Pegel.app
echo "Installed: /Applications/Pegel.app ($(defaults read /Applications/Pegel.app/Contents/Info CFBundleShortVersionString), $(defaults read /Applications/Pegel.app/Contents/Info PegelCommit))"
