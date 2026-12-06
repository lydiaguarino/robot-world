# Art inbox

Drop new pictures in this folder, then tell Claude (or run the import tool yourself).

**Everything here except this README is ignored by Git**, so the large raw originals (about
3 MB each) are never committed. Keep your own copies of the originals. Only the processed
versions in `RobotWorld/Resources/Art.xcassets` are committed (about 1 MB each, JPEG quality 90,
same pixel size as the original, up to 1672 wide).

## Importing a background

```sh
cd art-inbox
../tools/import_background.sh "Sunlit Pixel Forest Clearing.png" bg_forest_clearing
```

Name backgrounds `bg_<place>` and add the name to `Models/BackgroundArt.swift` so the unit test
checks that it loads. Scenes show it with `BaseScene.setBackgroundArt(_:)`, which fills the scene
and keeps the pixels crisp.

## Current backgrounds

| Name | Picture |
|---|---|
| `bg_forest_clearing` | Sunlit Pixel Forest Clearing |
| `bg_forest_recycling_station` | Pixel Art Forest Recycling Station |
| `bg_forest_farmyard` | Sunny Pixel Forest Farmyard |
| `bg_harbor_dock` | Cozy Pixel Harbor Shipping Dock |
| `bg_village_crossroads` | Cozy Village Crossroads and Bridge |

## App icon

Not a background: run `tools/make_app_icon.sh "<file>"` instead. It needs a square picture,
crops 110 px off each side (iOS rounds the corners itself, so a rounded border drawn into the
picture would show as white slivers), scales to 1024x1024 and installs it as the `AppIcon`. The
result has no transparency, which iOS requires. Current icon: `Watercolor Robot World Adventure.png`.

## Not handled yet

Sprites with transparency and sprite sheets. When they arrive, see
`dragon-riders/tools/art_tool.swift` for how that project cuts them out.
