# Known Issues

## Limits right now
- A movement test, not a level: no puzzles, goals, sound or menus.
- Movement numbers (speed, jump, turning) are a first pass and have not been played by a person.
- **Tested only on Linux with a software renderer.** Not yet run on a Mac or a real graphics card; speed is unmeasured.
- The view is limited to one 4096 px stretch; layers do not repeat yet.
- Baghdev is designed but not in the scene until his role and rules are written.

## Art to improve
- The Mahua's painted leaves keep an ink outline while the foliage around has none: deliberate, but worth your eye.
- Leaves on shrubs are large and simple close up.
- In the first version she blends into the Mahua's trunk. In the evolved forest the tree stands in haze behind her; still worth watching at the red ribbon.
- **Speed on a real Mac is unmeasured.** The evolved forest draws many large see-through pictures. If it is not smooth, the shafts and mist layers are the first to thin out.
- The evolved forest has no vine yet, so climbing can only be tried in the first version (V).
- She cannot drop into the hollow under the log.
- Some vault moss hangs in straight-topped curtains, and one root end is visibly cut.
- When climbing, her hands hold a point in front of the vine rather than wrapping round it.
- The vine has no way onto the branch at its top yet.
- Turning round mirrors her, so the staff changes hands.
- From straight ahead or behind, the Traveller's bun shows only as a small rise, so those silhouettes rely on staff, hoops and hem.
- Views turned more than about 20 degrees from profile are drawn separately and cannot be posed by the side-view puppet.
- Baghdev's expressions are subtle by design; below about half size only eye and ears read.
- Faded bark is a colour treatment of the healthy tree; a hand-painted cracked version would be richer.

## Fixed in this session
| Problem | Cause |
|---|---|
| Arm snapped back when a reach ended | its timer was cleared while the pose was still fading out |
| Scene far too dark | shaders multiplied the texture by itself |
| Saved screenshots darker than the window | HDR 2D is linear; conversion added |
| Stair-stepped edges on rotated parts | nearest-pixel sampling when compositing |
