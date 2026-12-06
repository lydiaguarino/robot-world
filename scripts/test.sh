#!/usr/bin/env bash
# Run all unit tests on an iPad simulator.
set -euo pipefail   # pipefail: a failing xcodebuild fails the script even though we pipe to tail
source "$(dirname "$0")/lib.sh"

xcodebuild -project RobotWorld.xcodeproj -scheme RobotWorld \
  -destination "$DESTINATION" test 2>&1 | tail -25
echo "Tests passed."
