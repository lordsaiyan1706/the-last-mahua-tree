# The Last Mahua Tree

A story-driven 2D adventure platformer. An ancient Mahua tree stops blooming, the painted
patterns of the forest begin to fade, and a young traveller sets out to learn why.

![Chapter 1, painted in gouache, in the engine](art/concepts/evolution/gouache.webp)

**Status (2 Jan 2027, 0.93):** playable from the title screen to the end ([the whole journey](GAMEPLAY_WALKTHROUGH.md), [what is new](GAME_OVERHAUL_CHANGELOG.md)), six chapters with [The Lamp Road](docs/THE_LAMP_ROAD.md), [The Hornbill Tree](docs/THE_HORNBILL_TREE.md), [The Hidden Sky](docs/THE_HIDDEN_SKY.md), [The Water Stairs](docs/THE_WATER_STAIRS.md), [The Ridge of Winds](docs/THE_RIDGE_OF_WINDS.md), [The Night Garden](docs/THE_NIGHT_GARDEN.md) and [The Stepped Well](docs/THE_STEPPED_WELL.md), on Mac, [Windows](docs/WINDOWS.md), Linux and [Android](docs/ANDROID.md). Every place, creature and character is painted in one style: see the [art direction](docs/ART_DIRECTION.md) and the [asset library](docs/ASSET_LIBRARY.md).

## See it running

1. Install **Godot 4.7.2** (standard version, not .NET) from https://godotengine.org/download/archive/
2. Get the branch:
   ```bash
   git clone -b claude/cool-carson-vqgelh https://github.com/lordsaiyan1706/the-last-mahua-tree.git
   ```
3. In Godot's Project Manager choose **Import**, pick `game/project.godot`, then press **Play** (F5, or Cmd+B on a Mac).

| Control | Action |
|---|---|
| A / D or arrows | run (hold Shift to walk) |
| Space | jump; hold for higher; keep holding to glide once the scarf is awake |
| S under the open scarf | dive; let go to swoop up |
| W / S at a vine | climb; Space to let go |
| A D W S in water | swim; Space to kick, or leap out at the surface |
| Space again in the air | leap a second time (Chapter 3) |
| W at a living bamboo | climb it and bow it down; Space to be thrown |
| E | touch |
| J or left mouse | strike with the staff; hold and let go to bloom (Chapter 2) |
| B | send her light ahead (Chapter 4); remember (Chapters 5 and 6) |
| K or right mouse | River's Way: rush through danger (Chapter 2) |
| Esc | pause: continue, last light, restart, settings, main menu |
| - and = | zoom |

A gamepad works too: stick, A to jump, X to touch, Start to pause.

Two test forests remain. Open `scenes/golden.tscn` and press Cmd+R (F6 on Windows and Linux): B fades the tree, V compares with the first version.

## Technology in one paragraph

**Godot 4.7 with GDScript**, 2D renderer "Mobile" with HDR glow. Artwork is drawn by an
illustration kit in Python (`art/studio`), so every asset can be re-rendered at any size with a
consistent design. Reasons and trade-offs: [TECHNICAL_ARCHITECTURE.md](docs/TECHNICAL_ARCHITECTURE.md).

## Folders

| Path | Contents |
|---|---|
| `art/reference/` | your two concept sheets, untouched |
| `art/studio/` | source artwork: the kit and one file per subject |
| `art/concepts/` | boards for people to look at, including the character specifications |
| `game/` | the Godot project: `assets/` (exported art), `scenes/`, `src/`, `shaders/` |
| `docs/` | design, art bible, assets, architecture, roadmap, known issues |

## Rebuild the art

```bash
pip install numpy scipy scikit-image skia-python pillow
```
```bash
python3 art/studio/build.py
```
```bash
python3 art/studio/boards.py
```
```bash
python3 art/studio/export_maiden.py
```

## Documents
[**The story**](docs/STORY.md) · [The living forest](docs/LIVING_FOREST.md) · [Demo and trailer](docs/DEMO.md) · [Chapter 1](docs/CHAPTER_1.md) · [Chapter 2](docs/CHAPTER_2.md) · [Chapter 3](docs/CHAPTER_3.md) · [Chapter 4](docs/CHAPTER_4.md) · [Chapter 5](docs/CHAPTER_5.md) · [Chapter 6](docs/CHAPTER_6.md) · [Growing the game](docs/EVOLUTION.md) · [Towards a longer game](docs/LONGER_GAME.md) · [Android](docs/ANDROID.md) · [**Art direction**](docs/ART_DIRECTION.md) · [Opening and menus](docs/OPENING_AND_MENUS.md) · [Village research](docs/VILLAGE_RESEARCH.md) ·
[Visual evolution](docs/VISUAL_EVOLUTION.md) ·
[The Traveller](docs/characters/TRAVELLER.md) · [Baghdev](docs/characters/BAGHDEV.md) ·
[Game design](docs/GAME_DESIGN_DOCUMENT.md) · [Art bible](docs/ART_BIBLE.md) · [Asset register](docs/ASSET_REGISTER.md) ·
[Architecture](docs/TECHNICAL_ARCHITECTURE.md) · [Roadmap](docs/DEVELOPMENT_ROADMAP.md) · [Known issues](docs/KNOWN_ISSUES.md)
