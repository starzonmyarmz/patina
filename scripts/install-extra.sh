#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

scripts/build-app.sh
rm -rf /Applications/Patina.app
cp -R target/bundled/Patina.app /Applications/
echo "Installed /Applications/Patina.app"
