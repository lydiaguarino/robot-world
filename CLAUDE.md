# Robot World

A cozy iPad game built by a Girl Scout troop and Claude. Swift + SpriteKit, iPad only,
landscape. The game concept is not written down yet: when it is, it goes in
`docs/design/DESIGN.md`.

- **The GitHub issues and milestones are the source of truth** for what to build and in what
  order. Work one issue at a time.
- Design decisions belong in `docs/design/DESIGN.md`, not in code comments.

## Commands

```sh
scripts/build.sh   # build for an iPad simulator (regenerates the Xcode project first)
scripts/test.sh    # run all unit tests
```

Both pick whichever iPad simulator is installed. Run both before every PR.

The Xcode project is generated from `project.yml` with XcodeGen (`brew install xcodegen`).
**Edit `project.yml`, never the project settings in Xcode**, and commit the regenerated
`RobotWorld.xcodeproj` with your change.

## Architecture

```
RobotWorld/
  App/        app start-up (AppDelegate, SceneDelegate, GameViewController)
  Scenes/     one SKScene per screen; BaseScene, SceneID, SceneRouter, SceneFactory
  Nodes/      reusable sprite pieces (HotspotNode, Palette)
  Systems/    game rules. NO SpriteKit imports, so everything here is unit tested
  Models/     plain data types (BackgroundArt, WorldMap, sprite names)
  Data/       JSON content, so content can change without code
  Resources/  Assets.xcassets (app icon), Art.xcassets (scene art)
RobotWorldTests/   XCTest unit tests
art-inbox/         raw art uploads (git-ignored); tools/ imports them
```

Rules to keep:

- **Rules live in `Systems/` with tests.** Scenes only draw and forward taps.
- **Content lives in `Data/*.json`**, validated by a unit test that loads the real file.
- **Navigation goes through `SceneRouter`.** Add a case to `SceneID`, then to `SceneFactory`
  (the one place mapping an id to a scene class). Scenes receive the router in their
  initializer; no globals or singletons.
- **Changing game state lives in `World`** (`Systems/World.swift`: litter fields, the garden),
  held by the `SceneRouter` so it survives moving between scenes. Rules are plain classes in
  `Systems/` (`LitterField`, `Garden`) with a seedable random generator and an injectable clock;
  scenes only draw them (`LitterNode`, `GardenBedNode`). Robots added later should act on these
  same models, not on sprites.
- **SpriteKit `size` and scale:** to draw a sprite smaller, set `sprite.size` to the scaled size
  and leave `xScale` at 1. Setting `setScale` and then assigning `size` on the same sprite drew it
  at the wrong size (found while building `GardenBedNode`).
- **Tappable things are `HotspotNode`s** (`BaseScene.hotspot(...)`). Never read touches directly
  in a scene. Hotspot ids go in `node.name`. Tap targets are at least 72 scene units.
- **Touches hit the topmost node, even a picture that does nothing, so a tap area must sit above
  any art that overlaps it.** Z order: backgrounds -10, art around 0, tap areas 50, UI 100.
- **SpriteKit draws equal-`zPosition` nodes in no particular order** (`ignoresSiblingOrder` is
  on), so give overlapping nodes different z values.
- **Keep working in a fixed 1366x1024 scene** (`GameViewController.logicalSize`, `aspectFill`).
  On some iPads the edges are cropped, so put important UI inside `BaseScene.safeRect`.
- **Sprites** (litter, crops, plots) come from transparent sheets cut by `tools/cutout.swift`
  (see `art-inbox/README.md`); their names are in `Models/Sprites.swift`.
- **Art:** import backgrounds with `tools/import_background.sh` (see `art-inbox/README.md`), list
  them in `Models/BackgroundArt.swift`, show them with `BaseScene.setBackgroundArt(_:)`, and
  describe tap areas as fractions of the picture with `sprite.point(u:v:)` and
  `sprite.size(u:v:)` so they stay lined up. The art is 16:9 and the scene is 4:3, so the sides
  are letterboxed, not cropped (decision in #8, see `Systems/ArtLayout.swift`): the picture is as
  wide as the scene and centered, with dark green bars above and below (about 128 scene units
  each). Never put a tap area where the picture is cropped, because there is no cropping: tap
  areas on the art cannot leave the screen. iPads that are wider than 4:3 (the 11-inch ones)
  crop the *scene* by about 70 units top and bottom, which still leaves the whole picture.

## Debugging

Launch arguments (Xcode scheme, or `xcrun simctl launch <device> com.robotworld.game <arg>`).
Parsed by `Systems/DebugArguments.swift`; debug builds only, except `-showHotspots`.

- `-startScene <id>`: open any `SceneID` directly, e.g. `-startScene placeholder`
- `-showHotspots`: outline every tap area in magenta
- `-secondsPerStage <n>`: how long a crop growth stage lasts (default 12 s; the fastest crop is
  ripe after 6 stages). `-secondsPerStage 2` lets you watch the farmyard garden grow in a minute.
- `-tap 'start;Ellipse'`: tap those hotspots (by `node.name`) a few seconds after the scene opens,
  one every 3.5 seconds. `ground@900,150` taps `ground` at that scene spot (x,y in scene units,
  y up). The simulator cannot be tapped from the command line, so this is how a screenshot can
  show what a tap does.

`xcrun simctl io <device> screenshot x.png` saves the raw framebuffer, which is **portrait for a
landscape app** (the picture looks sideways). Rotate it with `sips -r 90 x.png`.

Say plainly in a PR which touch behavior could not be checked, and ask for it to be tried on the iPad.


## Git and GitHub

- One branch per issue: `issue-<n>-<slug>`. Open a PR whose body says `Closes #<n>` and describes
  what was tested and what was not. The owner merges PRs unless they ask you to. Do not stack a
  PR on another PR's branch: wait for the merge, then branch from `main` (a stacked PR that
  merges after its base has already landed never reaches `main`).
- Commit messages end with the `Co-Authored-By` line from your session instructions.
- Personal build settings (Apple signing team) live in the git-ignored `Config/Local.xcconfig`.
  Never commit a team ID. See `Config/Local.xcconfig.example`.
- Keep PRs to one issue. If you find a separate bug, file a new issue with label `bug`.
