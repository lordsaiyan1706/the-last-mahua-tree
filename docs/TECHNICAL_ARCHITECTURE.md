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
| `game/scenes/look_dev.tscn`, `game/src/look_dev.gd` | the look-development scene |
| `game/shaders/sway` | wind; `memory`: colour draining from patterns; `shafts`: falling light |

## 5. Checking without a monitor

```bash
godot --headless --path game --import
```
```bash
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path game --resolution 1920x1080 -- --bloom=1 --x=2048 --shot=/tmp/shot.png
```
Options after `--`: `--bloom=0..1`, `--x=`, `--y=`, `--zoom=`, `--shot=file.png`.

## 6. Planned for gameplay (Milestone 4)
`CharacterBody2D` with a tuned acceleration model (coyote time, jump buffering, variable height);
`Skeleton2D` + `AnimationTree` for blending; springs for scarf, bun and basket; a camera with
look-ahead and framing zones; collision drawn from the same ground profile as the artwork.
