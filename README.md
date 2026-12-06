# Robot World

A cozy iPad game built by a Girl Scout troop and Claude. Swift + SpriteKit, iPad only, landscape.

- **The plan:** the [issues](../../issues) and [milestones](../../milestones) on GitHub
- **The design:** [`docs/design/DESIGN.md`](docs/design/DESIGN.md) (the concept is still to be written)
- **Notes for Claude:** [`CLAUDE.md`](CLAUDE.md)

## What you need

- A Mac with **Xcode**
- **XcodeGen**, which makes the Xcode project from `project.yml`: `brew install xcodegen`

## Run it in the Simulator

```sh
xcodegen generate
open RobotWorld.xcodeproj
```

Choose an iPad in the device menu at the top of Xcode and press the Play button.
The game is landscape only. If the Simulator shows it sideways, rotate the Simulator
with Cmd + right arrow.

## Run it on a real iPad

1. Plug the iPad into the Mac and tap "Trust" on the iPad.
2. In Xcode, sign in to your Apple ID (Xcode > Settings > Accounts). A free Apple ID works.
3. Find your **Team ID** in that same Accounts screen and put it in a file called
   `Config/Local.xcconfig` (it is git-ignored, so it stays private):

   ```
   DEVELOPMENT_TEAM = YOURTEAMID
   ```

   (`Config/Local.xcconfig.example` shows the format.) Then run `xcodegen generate`.
4. Pick the iPad as the run destination and press Play.
5. The first time, on the iPad go to Settings > General > VPN & Device Management and
   trust your developer app.

With a free Apple ID the app stops opening after **7 days**; just run it from Xcode again.
Only a paid Apple Developer account ($99 a year) is needed for TestFlight or the App Store.

## Build and test from the terminal

```sh
scripts/build.sh   # builds for an iPad simulator
scripts/test.sh    # runs the unit tests
```

## Project layout

```
RobotWorld/        the game (App, Scenes, Nodes, Systems, Models, Data, Resources)
RobotWorldTests/   unit tests
art-inbox/         raw art uploads (git-ignored) and how to import them
docs/              design notes
scripts/           build and test scripts
tools/             art import tool
project.yml        the Xcode project definition (XcodeGen)
```

See [`CLAUDE.md`](CLAUDE.md) for the rules about where code goes, and
[`art-inbox/README.md`](art-inbox/README.md) for adding art.
