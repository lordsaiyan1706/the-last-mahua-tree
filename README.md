# The Last Mahua Tree

A story-driven 2D adventure platformer. An ancient Mahua tree stops blooming, the painted
patterns of the forest begin to fade, and a young traveller sets out to learn why.

![The Mahua in bloom, rendered in the engine](art/concepts/forest_in_engine_bloom.webp)

**Status (26 Dec 2026):** fresh start in Godot. Repository reset, art direction and the first four
concepts are done and running in the engine. There is **no gameplay yet**: that comes after the
character and environment art (see the [roadmap](docs/DEVELOPMENT_ROADMAP.md)).

## See it running

1. Install **Godot 4.7.2** (standard version, not .NET) from https://godotengine.org/download/archive/
2. Get the branch:
   ```bash
   git clone -b claude/cool-carson-vqgelh https://github.com/lordsaiyan1706/the-last-mahua-tree.git
   ```
3. In Godot's Project Manager choose **Import**, pick `game/project.godot`, then press **Play** (F5, or Cmd+B on a Mac).

| Control | Action |
|---|---|
| Left / Right | move the camera |
| Up / Down, mouse wheel | zoom |
| Space | the Mahua fades, or blooms again |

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

## Documents
[The Traveller](docs/characters/TRAVELLER.md) · [Baghdev](docs/characters/BAGHDEV.md) ·
[Game design](docs/GAME_DESIGN_DOCUMENT.md) · [Art bible](docs/ART_BIBLE.md) · [Asset register](docs/ASSET_REGISTER.md) ·
[Architecture](docs/TECHNICAL_ARCHITECTURE.md) · [Roadmap](docs/DEVELOPMENT_ROADMAP.md) · [Known issues](docs/KNOWN_ISSUES.md)
