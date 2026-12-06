#!/usr/bin/env bash
# Shared helpers for build.sh and test.sh. Source this file; do not run it.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# Regenerate the Xcode project from project.yml so it is never out of date.
if command -v xcodegen >/dev/null 2>&1; then
  xcodegen generate --quiet
else
  echo "warning: xcodegen not installed (brew install xcodegen); using the committed project" >&2
fi

# Pick the first available iPad simulator, so nothing is hard-coded to one model.
SIM_ID="$(xcrun simctl list devices available | grep -m1 'iPad' | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}')"
if [ -z "$SIM_ID" ]; then
  echo "error: no iPad simulator found. Install one in Xcode > Settings > Components." >&2
  exit 1
fi
DESTINATION="platform=iOS Simulator,id=$SIM_ID"
