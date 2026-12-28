#!/bin/sh
# Builds the public demo for Mac, Windows and Linux into game/export. Needs Godot 4.7.2 with its export templates.
#   sh release/build_demo.sh            GODOT=/path/to/godot if it is not on the path
set -e
cd "$(dirname "$0")/.."
G=${GODOT:-godot}; E=game/export
mkdir -p $E/windows $E/linux
$G --headless --path game --import
$G --headless --path game --export-release "Demo Mac"
$G --headless --path game --export-release "Demo Windows"
$G --headless --path game --export-release "Demo Linux"
cd release; zip -q "../$E/TheLastMahuaTree_Demo_Mac.zip" "READ ME FIRST.txt" LICENSES.txt
cp "READ ME FIRST.txt" LICENSES.txt ../$E/windows/; cp "READ ME FIRST.txt" LICENSES.txt ../$E/linux/
cd ../$E; rm -f TheLastMahuaTree_Demo_Windows.zip TheLastMahuaTree_Demo_Linux.zip
(cd windows; zip -qr ../TheLastMahuaTree_Demo_Windows.zip .); (cd linux; zip -qr ../TheLastMahuaTree_Demo_Linux.zip .)
ls -la *.zip
