# Known Issues

## Limits right now
- A movement test, not a level: no puzzles, goals, sound or menus.
- Movement numbers (speed, jump, turning) are a first pass and have not been played by a person.
- **Tested only on Linux with a software renderer.** Not yet run on a Mac or a real graphics card; speed is unmeasured.
- The view is limited to one 4096 px stretch; layers do not repeat yet.
- Baghdev is designed but not in the scene until his role and rules are written.

## Art to improve
- Mid-distance crowns still show some flat patches between leaves.
- Ferns look scratchy at small sizes.
- The centre of the ground, deep below the path, is plain red where the bands run out.
- **She blends into the Mahua's trunk** when passing in front of it: both are warm and densely patterned. Needs a fix in level art (soften the tree behind the path) before the vertical slice.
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
