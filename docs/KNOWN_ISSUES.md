# Known Issues

## Limits right now
- No gameplay, sound or menus. The scene is for judging the look.
- Characters are standing pictures; animation is the next milestone.
- **Tested only on Linux with a software renderer.** Not yet run on a Mac or a real graphics card; speed is unmeasured.
- The view is limited to one 4096 px stretch; layers do not repeat yet.
- Baghdev exists as a concept and an exported picture but is not in the scene, pending review.

## Art to improve
- Mid-distance crowns still show some flat patches between leaves.
- Ferns look scratchy at small sizes.
- The centre of the ground, deep below the path, is plain red where the bands run out.
- Baghdev: legs are a little tubular and the head-to-neck join could be softer.
- Faded bark is a colour treatment of the healthy tree; a hand-painted cracked version would be richer.

## Fixed in this session
| Problem | Cause |
|---|---|
| Scene far too dark | shaders multiplied the texture by itself |
| Saved screenshots darker than the window | HDR 2D is linear; conversion added |
| Stair-stepped edges on rotated parts | nearest-pixel sampling when compositing |
