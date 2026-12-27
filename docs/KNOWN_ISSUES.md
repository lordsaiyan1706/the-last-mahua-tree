# Known Issues

## Limits right now
- No gameplay, sound or menus. The scene is for judging the look.
- Characters are standing pictures; animation is the next milestone.
- **Tested only on Linux with a software renderer.** Not yet run on a Mac or a real graphics card; speed is unmeasured.
- The view is limited to one 4096 px stretch; layers do not repeat yet.
- Baghdev is designed but not in the scene until his role and rules are written.

## Art to improve
- Mid-distance crowns still show some flat patches between leaves.
- Ferns look scratchy at small sizes.
- The centre of the ground, deep below the path, is plain red where the bands run out.
- Poses on the character boards are single key poses, not animation. Timing and blending are untested.
- From straight ahead or behind, the Traveller's bun shows only as a small rise, so those silhouettes rely on staff, hoops and hem.
- Views turned more than about 20 degrees from profile are drawn separately and cannot be posed by the side-view puppet.
- Baghdev's expressions are subtle by design; below about half size only eye and ears read.
- Faded bark is a colour treatment of the healthy tree; a hand-painted cracked version would be richer.

## Fixed in this session
| Problem | Cause |
|---|---|
| Scene far too dark | shaders multiplied the texture by itself |
| Saved screenshots darker than the window | HDR 2D is linear; conversion added |
| Stair-stepped edges on rotated parts | nearest-pixel sampling when compositing |
