#!/usr/bin/env bash
# Build the game for an iPad simulator.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

xcodebuild -project RobotWorld.xcodeproj -scheme RobotWorld \
  -destination "$DESTINATION" -quiet build
echo "Build succeeded."
