#!/usr/bin/env bash
# Makes the app icon from a picture in art-inbox/ and installs it in Assets.xcassets.
#
#   tools/make_app_icon.sh <input image> [inset]
#
# Crops <inset> pixels off every side (default 110), scales to 1024x1024 and saves it as
# AppIcon.png. The inset removes any rounded corners or border drawn into the picture: iOS
# rounds the icon itself, so a baked-in white corner would show as a sliver. The input must be
# square. Use inset 0 for a picture that already fills the square.
set -euo pipefail
if [ $# -lt 1 ]; then sed -n '2,9p' "$0"; exit 1; fi
IN="$1"; INSET="${2:-110}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/RobotWorld/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
W=$(sips -g pixelWidth "$IN" | awk '/pixelWidth/{print $2}')
H=$(sips -g pixelHeight "$IN" | awk '/pixelHeight/{print $2}')
[ "$W" = "$H" ] || { echo "error: the icon must be square (is ${W}x${H})" >&2; exit 1; }
SIDE=$((W - 2 * INSET))
TMP="$(mktemp -d)"
sips -c "$SIDE" "$SIDE" --cropOffset "$INSET" "$INSET" "$IN" --out "$TMP/c.png" >/dev/null
sips --resampleHeightWidth 1024 1024 "$TMP/c.png" --out "$OUT" >/dev/null
rm -rf "$TMP"
echo "Wrote $OUT ($(sips -g hasAlpha "$OUT" | awk '/hasAlpha/{print "alpha: "$2}'))"
