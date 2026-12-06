# Robot World

A cozy iPad game (Swift + SpriteKit, landscape). The full architecture and workflow notes are
written up in #5; this file currently holds only what later tickets have added.

## Debugging

Launch arguments (Xcode scheme, or `xcrun simctl launch <device> com.robotworld.game <arg>`).
Parsed by `Systems/DebugArguments.swift`; debug builds only, except `-showHotspots`.

- `-startScene <id>`: open any `SceneID` directly, e.g. `-startScene placeholder`
- `-showHotspots`: outline every tap area in magenta
- `-tap 'start;Ellipse'`: tap those hotspots (by `node.name`) a few seconds after the scene opens,
  one every 3.5 seconds. `ground@900,150` taps `ground` at that scene spot (x,y in scene units,
  y up). The simulator cannot be tapped from the command line, so this is how a screenshot can
  show what a tap does.

`xcrun simctl io <device> screenshot x.png` saves the raw framebuffer, which is **portrait for a
landscape app** (the picture looks sideways). Rotate it with `sips -r 90 x.png`.

Say plainly in a PR which touch behavior could not be checked, and ask for it to be tried on the iPad.
