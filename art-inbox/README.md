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

## Sprite sheets (transparent background)

`tools/cutout.swift` cuts a sheet into one image per sprite and installs them in
`Art.xcassets` as `<prefix>_<row>_<column>` (counting from 1, reading order):

```sh
swiftc -O tools/cutout.swift -o /tmp/cutout
/tmp/cutout "art-inbox/<sheet>.png" <prefix> [--only 2_1,2_2] [--contact /tmp/check.png]
```

It finds each sprite as a connected shape and attaches small fragments (glass shards, crumbs) to
the nearest bigger shape. `--contact` writes a picture of everything it found, so you can check
it before trusting the result. `--only` installs just some. Options for awkward sheets
(`--join`, `--small`, `--attach`, `--min`, `--alpha`) are explained at the top of the file.

| Prefix | Sheet | Contents |
|---|---|---|
| `litter` | Watercolor Litter Sprite Sheet | 37 pieces of litter (4 rows). The two foam containers in row 4 stay together as one sprite because their soft edges touch. |
| `crop` | Pixel Art Farm Crop Growth Sprite Sheet | 6 crops (rows: cabbage, carrot, tomato, wheat, corn, pumpkin) x 7 growth stages (columns, seeds to ripe). Cut with `--join 0` because the ripe plants nearly touch. |
| `plot` | Pixel Farm Plot Tiles and Accessories | Only `plot_2_1` (empty wooden-fenced bed) is installed so far. Run again without `--only` if more is needed. |

The names are listed in `Models/Sprites.swift`; a unit test checks they all load.

## Not handled yet

Animated sprite sheets (frames that play in order).
