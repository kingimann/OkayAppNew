#!/usr/bin/env bash
# Makes build/Okay.app from an object file, on a Mac with Xcode: ios/app.sh <simulator|phone> <object file>
# The object file comes from OkayScript: okayscript build src/main.okay --target ios-sim-arm64 (or ios-arm64) -o build/okay.o
# An app for a phone must also be signed with your Apple account before the phone will run it.
set -euo pipefail
where=$1 object=$2
cd "$(dirname "$0")/.."
case $where in
    simulator) sdk=iphonesimulator target=arm64-apple-ios15.0-simulator ;;
    phone) sdk=iphoneos target=arm64-apple-ios15.0 ;;
    *) echo "app.sh: simulator or phone, not $where" >&2; exit 2 ;;
esac
app=build/Okay.app
rm -rf "$app"
mkdir -p "$app"
xcrun --sdk $sdk clang -target $target -o "$app/Okay" "$object" -framework UIKit -framework Foundation -lobjc
cp ios/Info.plist ios/AppIcon*.png "$app/"
if [ "$where" = simulator ]; then codesign --force --sign - "$app"; fi
echo "made $app"
