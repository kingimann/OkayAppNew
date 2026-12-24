#!/usr/bin/env bash
# The tour (tests/tour.okay) in an iPhone simulator, with a picture at each stop in build/shots. On a Mac with Xcode:
#   tests/simulator.sh <the tour's object file> [<the app's object file>]
# With the app's own object file, that is then started once too: it must still be running, with the tour's data.
set -euo pipefail
cd "$(dirname "$0")/.."
id=app.okay.social
mkdir -p build/shots
device=$(xcrun simctl list devices available | grep -E "iPhone" | tail -1 | grep -oE "[0-9A-F-]{36}")
xcrun simctl boot "$device" || true
xcrun simctl bootstatus "$device" -b >/dev/null
ios/app.sh simulator "$1"
xcrun simctl uninstall "$device" $id || true
xcrun simctl install "$device" build/Okay.app
data=$(xcrun simctl get_app_container "$device" $id data)
mkdir -p "$data/Documents"
: > build/tour.log
xcrun simctl launch --console-pty "$device" $id > build/tour.log 2>&1 &
launch=$!
taken=0
for _ in $(seq 1 1800); do   # at most about ten minutes, when the pictures are slow
    lines=$(wc -l < build/tour.log)
    while [ "$taken" -lt "$lines" ]; do
        taken=$((taken + 1))
        line=$(sed -n "${taken}p" build/tour.log | tr -d '\r')
        case $line in 
            SHOT*)
                sleep 1   # what was just pressed or typed is on the screen by then
                xcrun simctl io "$device" screenshot "build/shots/${line#SHOT }.png" >/dev/null 2>&1
                touch "$data/Documents/picture-taken" ;;
        esac
    done
    if grep -q "^TOUR " build/tour.log || ! kill -0 $launch 2>/dev/null; then break; fi
    sleep 0.2
done
xcrun simctl terminate "$device" $id || true
cat build/tour.log
if ! grep -q "^TOUR PASSED" build/tour.log; then
    xcrun simctl io "$device" screenshot build/shots/end.png || true
    find ~/Library/Logs/DiagnosticReports -name "Okay*" -exec head -c 6000 {} \; || true
    exit 1
fi
if [ $# -gt 1 ]; then
    if ls "$data/Documents/" | grep -E "^(post|face)-"; then echo "photos left after Erase everything"; exit 1; fi
    grep -q "My first post" "$data/Documents/okay.json"
    ios/app.sh simulator "$2"
    xcrun simctl install "$device" build/Okay.app
    pid=$(xcrun simctl launch "$device" $id | awk '{print $2}')
    sleep 5
    kill -0 "$pid"
    xcrun simctl ui "$device" appearance dark
    sleep 2
    xcrun simctl io "$device" screenshot build/shots/17-app-dark.png
    echo "the app is running"
fi
