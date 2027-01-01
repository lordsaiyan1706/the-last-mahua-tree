# Technical Architecture

## 1. Repository reset (26 Dec 2026)

**Audit.** One branch, clean working tree, nothing stashed, everything pushed. The Unity project
(226 files under `Assets/`) had never been opened in Unity: no scenes or prefabs existed, only an
editor script meant to generate them. 11 MB of history, no large binaries.

**Decision: clean this repository rather than open a new one.** History is small, it holds nothing
private or unrelated, and keeping one address avoids a dead repository. A new repository would only
have been better if history were bloated or shared with other work.

| | What | Why |
|---|---|---|
| Removed | `Assets/`, `Packages/`, `ProjectSettings/`, `Tools/`, Unity git settings | Unity-only code, scenes and settings |
| Removed | 118 generated sprites, 25 synthesized sounds, their previews and generators | Quality below the new bar; not to be reused |
| Removed | Old documents | Rewritten; story, rules and open questions carried into the new ones |
| Kept, unmodified | First concept sheet, now `art/reference/concept_sheet_v1_baghdev.webp` | The original visual reference |
| Added | Second concept sheet, `art/reference/concept_sheet_v2.webp` | The new reference |

Everything removed is still in Git at commit `b3298f1`. To look at it:
`git show b3298f1:GAME_DESIGN_DOCUMENT.md`.

## 2. Engine choice

| Option | For | Against | Verdict |
|---|---|---|---|
| **Godot 4.7** | Real 2D engine (pixel coordinates, 2D lights, skeletons, particles, shaders). Scenes are readable text, so Claude Code can write, diff and *run* them here without a window. Small, free, MIT licence, no royalties. Runs natively on Apple Silicon. Exports to macOS, Windows, Linux, iOS, Android. | Consoles need a porting partner. Smaller asset store. | **Chosen** |
| Unity 6 | Mature, console support, large store | Needs a licensed editor, so it could not be run or tested in this environment, which is exactly what failed before. Scenes are hard to author as text. | Rejected |
| Unreal | High-end rendering | Built for 3D; heavy for one person and for 2D | Rejected |
| Web stack (Phaser, Pixi) | Instantly shareable | Would have to build editor, animation and packaging ourselves; weaker path to stores | Rejected |
| GameMaker | Quick for 2D | Closed format, weaker shaders and tooling for automation | Rejected |

**Version:** 4.7.2, not 4.8. 4.8 came out on 10 Dec 2026; 4.7 has had two rounds of fixes. Revisit at 4.8.1.
**Language:** GDScript. Fast to iterate, no build step, and nothing here needs C#.

## 3. Key decisions

- **Characters are cut-out puppets, not frame-by-frame sprites.** One drawing per body part, moved
  by a skeleton. The design is identical in every frame because it *is* the same drawing; motion runs
  at full frame rate; poses blend instead of snapping, which the movement quality we want depends on.
  Trade-off: turning toward the camera needs separately drawn views.
- **Art is authored in code** (`art/studio`). Precise, repeatable, resolution-free, and every part
  shares one light and palette. Trade-off: slower to sketch loosely than with a brush.
- **AI image generation is not used.** No image model is connected here. An open model could be
  downloaded, but it cannot keep a character identical across parts, and models trained on scraped
  Gond paintings raise a consent question that is yours to decide, not mine.
- **1 pixel = 1 world unit**, 1920x1080 base view. Textures of characters are exported at twice their
  on-screen size so close-ups stay sharp.
- **HDR 2D with glow** gives flowers and motes real light without painting halos into everything.

## 4. What exists now

| File | Role |
|---|---|
| `art/studio/kit.py` | splines, contour patterns, lanes, light, grain, ink line |
| `art/studio/{traveller,baghdev,mahua,forest}.py` | the drawings, split into parts or layers |
| `art/studio/build.py` | renders and exports everything in parallel |
| `art/studio/maiden.py`, `export_maiden.py` | paints the Traveller of 0.87 and lays her out as skins for the game |
| `art/studio/export_puppet.py` | the cut of the earlier Traveller (until 0.86), plus the ground line and vine |
| `game/src/piece.gd` | a painted net that bends: arms, legs, back, dress, scarf, braid, canopy |
| `game/src/strand.gd` | a chain of points with weight: scarf, braid, belt ends |
| `art/studio/painterly.py`, `golden.py`, `scene_golden.py` | natural painting, the forest pieces, and their placement |
| `art/studio/chapter1.py`, `stage.py`, `scene_chapter1.py` | Chapter 1's ground, props and animals; writes its scene. One line drives both painting and collision |
| `game/src/world.gd` | shared by every forest scene: layers, air, light pools, lamps, shadows, camera |
| `game/src/chapter.gd` | what every chapter shares: lights, gathering, hints, touch, story moments, falling, saving |
| `game/scenes/chapter1.tscn`, `chapter2.tscn` and their scripts | what happens in each chapter |
| `game/src/{journey,menu,title,opening}.gd` | chapter order and saves, menus, title screen, opening |
| `game/src/{water,current,drifter,fish}.gd`, `game/shaders/{water,falls,stream}` | water that rises, clears and flows; turtles, logs, fish |
| `game/src/{rope,bend,gust,shard,hurdle,moth_queen}.gd`, `game/shaders/rain` | vines, living bamboo, storm wind, splinters, felled bamboo, the Pale Moth, rain |
| `art/studio/chapter3.py`, `scene_chapter3.py` | the Bamboo Realm's art and placement |
| `game/src/{foe,choked}.gd`, `art/studio/foes.py` | what the Fade has made, and the Choked Root |
| `game/src/village.gd`, `game/shaders/village`, `art/studio/{village,scene_village}.py` | the painted village of the opening, and how its colour drains |
| `art/studio/chapter2.py`, `scene_chapter2.py` | the river's ground, animals and props; writes its scene |
| `game/src/{fade,crumble,spring,updraft}.gd`, `game/shaders/{fade,warm_air}` | the chase and its falling boughs, mushrooms, warm air |
| `game/src/sound.gd`, `art/studio/sound.py` | plays every sound; synthesises every sound |
| `game/src/{page,deer,bird,push_stone,mahua_tree}.gd` | words and menu, animals, the stone, the tree's state |
| `game/tests/{chapter1,chapter2,chapter3}.tscn`, `saving.gd`, `menus.gd` | play whole chapters; check saving, menus and the opening |
| `game/scenes/golden.tscn`, `game/src/golden.gd` | the first piece of evolved forest, a place to try things |
| `game/scenes/forest.tscn`, `game/src/forest.gd` | the first version, kept for comparison (V) |
| `game/shaders/depth, air, rays, mist, mahua_light, rim, vignette` | the atmosphere |
| `game/tests/walkthrough.tscn`, `compare.gd` | walks the whole forest; switches versions |
| `game/src/traveller.gd` | movement: input, speed, jumping, climbing |
| `game/src/puppet.gd` | the body: poses, gait, limb solving, springs, scarf, face |
| `game/tests/motion.tscn` | measures movement and lays it out frame by frame |
| `game/shaders/sway` | wind; `memory`: colour draining from patterns; `shafts`: falling light |

## 5. How the Traveller is animated

**Weight and feeling.** A jump starts with 0.05 s in the knees (`GATHER`). `puppet.gd` stretches her in the air and presses her flat on landing with a spring
anchored at her feet (`_squash`), more the harder she falls. `world.gd` answers a landing (`_touchdown`): dust to both sides, a ring through the grass
(global shader value `thump`), boughs that give, a dip of the camera. `chapter.gd` picks a feeling (`_feels`: afraid, tired, joyful, wonder, cold), and the puppet shows
it in her back, head, arms and face. To look at one: `-- --feel=afraid`.

`traveller.gd` decides where she goes and tells `puppet.gd` her speed, ground contact and action. The puppet never moves her.

| Part | How |
|---|---|
| Legs | Foot positions come first, knees are solved from them. A planted foot travels back at exactly her speed, so it cannot slide. The foot rolls from heel to ball. |
| Walk to run | One gait whose stride, timing, lift and lean change smoothly with speed |
| Staff | When walking, its tip stands on the ground for about half of each cycle; the angle follows from hand and tip. When running or jumping it is carried. |
| Slopes | Each foot finds its own ground height |
| States | idle, move, air, skid, climb, reach: weights ease between them, so nothing snaps |
| Weight | Landing pushes a spring in the knees; bun, basket, skirt and lean follow on their own springs |
| Scarf | A simulated chain of nine points with wind, drawn as a bending strip |
| Outline | Every part has an ivory silhouette drawn before all others, so the edge surrounds the whole figure |

**Trade-off:** movement is written in code rather than on the editor's animation timeline. That buys feet that never slide and
smooth blending; the cost is that poses are changed as numbers in `puppet.gd`, not by dragging keys. Story moments
that need hand-posed acting can still be added later with the timeline.

## 6. Checking without a monitor

```bash
godot --headless --path game --import
```
```bash
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path game --resolution 1920x1080 -- --bloom=1 --zoom=0.62 --camera=2048,890 --shot=/tmp/shot.png
```
Options after `--`: `--bloom=0..1`, `--x=` (Traveller), `--camera=x,y` (fixed view), `--zoom=`, `--demo` (or `--demo=log`, `tree`, `vault`), `--shot=file.png`.

Tests (numbers only, a few seconds each):
```bash
godot --headless --path game res://tests/motion.tscn
```
```bash
godot --headless --fixed-fps 60 --path game res://tests/walkthrough.tscn
```
```bash
godot --headless --path game -s res://tests/compare.gd
```
A film of a fixed demonstration:
```bash
xvfb-run -a godot --path game --write-movie /tmp/out.avi --fixed-fps 30 -- --zoom=1.7 --demo
```

## 7. Planned for gameplay (Milestone 4)
Movement tuned by playing; camera framing zones; interaction with real objects; footstep dust and sound
(the puppet already signals each step).

**Preparing after an update.** Started from Godot, `journey.gd` compares every picture and sound with Godot's copy (`_out_of_date`). If any is new or changed it runs Godot's own `--import` in the background, then loads everything afresh. A chapter whose script or files are broken is never opened as a black screen: it says so.
