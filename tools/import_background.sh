#!/usr/bin/env bash
# Imports a full-scene background from art-inbox/ into RobotWorld/Resources/Art.xcassets.
#
#   tools/import_background.sh <input image> <name> [maxWidth]
#
# Saves a JPEG (quality 90) image set called <name>, shrunk to at most maxWidth (default 1672,
# the size the first art arrived at). Never enlarges.
# Scenes show it with BaseScene.setBackgroundArt(_:), which uses nearest-neighbor filtering.
set -euo pipefail

if [ $# -lt 2 ]; then sed -n '2,9p' "$0"; exit 1; fi
IN="$1"; NAME="$2"; MAXW="${3:-1672}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SET="$ROOT/RobotWorld/Resources/Art.xcassets/$NAME.imageset"

mkdir -p "$SET"
W=$(sips -g pixelWidth "$IN" | awk '/pixelWidth/{print $2}')
if [ "$W" -gt "$MAXW" ]; then
  sips -s format jpeg -s formatOptions 90 --resampleWidth "$MAXW" "$IN" --out "$SET/$NAME.jpg" >/dev/null
else
  sips -s format jpeg -s formatOptions 90 "$IN" --out "$SET/$NAME.jpg" >/dev/null   # never enlarge
fi

cat > "$SET/Contents.json" <<JSON
{
  "images" : [ { "filename" : "$NAME.jpg", "idiom" : "universal" } ],
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON
echo "Imported $NAME ($(du -h "$SET/$NAME.jpg" | cut -f1))"
