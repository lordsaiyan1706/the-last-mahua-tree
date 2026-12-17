# Asset Register

Status key: **P** = procedural placeholder (Tools/ArtGen) · **F** = final · **—** = not started.
Every placeholder is meant to be replaced by final art at the same path. Import settings come
from `Assets/Art/art_manifest.json`.

## Characters

### Traveller: `Assets/Art/Characters/Traveller/<Anim>/traveller_<anim>_NN.png` (256×256, PPU 150, pivot at feet)

| Animation | Frames | FPS | Loop | Status | Final art needs |
|---|---|---|---|---|---|
| Idle | 6 | 8 | yes | P | 8–12 frames, breathing + scarf |
| Walk | 8 | 10 | yes | P | 8–10 |
| Run | 8 | 14 | yes | P | 8–10, scarf/staff follow-through |
| Jump | 3 | 10 | no | P | 3 (take-off, rise) |
| Fall | 3 | 8 | yes | P | 3 |
| Land | 2 | 14 | no | P | 2–3 |
| Climb | 6 | 9 | yes | P | 6–8, staff stowed |
| Swim | 6 | 8 | yes | P | 6–8, horizontal |
| Interact | 3 | 10 | no | P | 3–4 (reach, touch) |
| Hurt | 2 | 10 | no | P | 2 |
| Celebrate | 4 | 8 | yes | P | 4–6, staff raised |
| Push | 6 | 7 | yes | P | 6–8, leaning into the block, staff stowed |

Animator: `Assets/Animations/Traveller/Traveller.controller` (one state per animation, generated).

### Wildlife (`Assets/Art/Characters/Wildlife`, PPU 128)

| Asset | Files | Status | Final art needs |
|---|---|---|---|
| Spotted deer | `Deer/deer_graze_00..01`, `deer_alert`, `deer_run_00..03` (384×256, pivot at hooves) | P | idle 8, graze 8, alert 3, run 8 |
| Small bird | `Bird/bird_{perch,peck,up,mid,down}` (64×64) | P | perch 4, fly 6 |

### Not started
| Asset | Type | Frames needed | Milestone |
|---|---|---|---|
| Baghdev (tiger guardian) | Character | idle breathing 16, walk 12, head turn 6, sit 8, lie 8, tail loop 12 (separate layer), blink 3 | M3 [REVIEW] |
| Storykeeper (owl) | Character | perch idle 8, blink 3, head turn 6, fly 8, land 4 | M2–M3 [REVIEW] |
| Bamboo Guardian | Character | idle 8, walk 10, work 8 | M5 [REVIEW] |

| Fish | Wildlife | swim 6 | M5 (Ch2) |

## Environment, Chapter 1 / Forest

| Asset | Path | Size | Type | Status |
|---|---|---|---|---|
| Parallax: sky | `Backgrounds/Forest/bg_0_sky.png` | 2048×1152 | tiling | P |
| Parallax: far trees | `Backgrounds/Forest/bg_1_far_trees.png` | 2048×1152 | tiling | P |
| Parallax: mid trees | `Backgrounds/Forest/bg_2_mid_trees.png` | 2048×1152 | tiling | P |
| Parallax: foreground ferns | `Backgrounds/Forest/fg_foliage.png` | 2048×512 | tiling | P |
| Landmark: the Mahua tree | `Environments/Forest/mahua_tree_hero.png` | 1024×1024 | sprite | P |
| Feather collectible | `Props/Collectibles/feather.png` | 128×128 | sprite | P |
| Mahua flower collectible | `Props/Collectibles/mahua_flower.png` | 128×128 | sprite | P |
| Checkpoint marker (active, glowing) | `Props/Forest/checkpoint_stone_active.png` | 128×192 | sprite | P |
| Checkpoint marker (inactive) | `Props/Forest/checkpoint_stone_inactive.png` | 128×192 | sprite | P |
| Moving log platform (3 u) | `Props/Forest/log_platform.png` | 384×80 | sprite | P |
| Hazard bramble strip | `Props/Forest/thorns.png` | 256×64 | tiling | P |
| Climbable vine, tiles vertically | `Props/Forest/vine.png` | 96×256 | tiling | P |
| One-way branch, tiles horizontally | `Tilesets/Forest/branch_platform.png` | 256×56 | tiling | P |
| Grass/moss edge strip (LineRenderer) | `Tilesets/Forest/grass_top.png` | 256×96 | tiling | P |
| Seamless soil fill (TerrainShape material) | `Tilesets/Forest/soil_fill.png` | 256×256 | tiling | P |
| Water body tile (translucent) | `Tilesets/Forest/water_body.png` | 256×256 | tiling | P |
| Water surface strip | `Tilesets/Forest/water_surface.png` | 256×40 | tiling | P |
| Particle: leaf | `VFX/leaf.png` | 48×48 | sprite | P |
| Particle: soft dot (dust, motes) | `VFX/soft_dot.png` | 32×32 | sprite | P |
| Particle: mustard dot | `VFX/soft_dot_mustard.png` | 32×32 | sprite | P |

## Chapter 1 additions (`Assets/Art`)

| Asset | Path | Size / PPU | Status | Notes |
|---|---|---|---|---|
| Settlement hut A / B | `Environments/Forest/hut_a.png`, `hut_b.png` | 640×512 / 100 | P | **[REVIEW]** depiction of a Gond settlement |
| The bare Mahua (Chapter 1 end) | `Environments/Forest/mahua_tree_bare.png` | 1024×1024 / 100 | P | Bare limbs, no blossom |
| Lever off / on | `Props/Puzzles/lever_off.png`, `lever_on.png` | 192×256 / 128 | P | |
| Pressure plate up / down | `Props/Puzzles/pressure_plate_up.png`, `_down.png` | 224×48 / 128 | P | Pivot on the ground line |
| Pushable block | `Props/Puzzles/pushable_block.png` | 160×160 / 128 | P | Collider 1.2 u |
| Bamboo gate | `Props/Puzzles/bamboo_gate.png` | 112×448 / 128 | P | Collider 0.75 × 3.4 u |
| Pattern shrine faded / vivid | `Props/Puzzles/pattern_shrine_faded.png`, `_vivid.png` | 256×384 / 128 | P | **[REVIEW]** motif is a placeholder |
| Root bridge segments ×3 | `Props/Puzzles/root_bridge_0..2.png` | 128×96 / 128 | P | Walkable top 12 px below image top |
| Interact prompt | `UI/interact_prompt.png` | 96×96 / 128 | P | No key glyph yet |

## Audio (`Assets/Audio`, 16-bit mono WAV, 22.05 kHz, synthesized by `Tools/AudioGen`)

All **P** (placeholder). No recordings and no music. Final audio: field recordings / foley; any
music must follow GDD §9 (nothing sacred or community-specific without permission).

| Cue (`Sfx`) | File(s) |
|---|---|
| Ambience bed (forest) | `Ambient/amb_forest_loop.wav` (24 s loop) |
| Stream (positional) | `Ambient/amb_stream_loop.wav` (8 s loop) |
| Footstep | `SFX/footstep_soil_00..03.wav` |
| Jump, Land, Splash, Hurt | `SFX/jump.wav`, `land.wav`, `splash.wav`, `hurt.wav` |
| CollectFlower, CollectFeather, Checkpoint | `SFX/collect_flower.wav`, `collect_feather.wav`, `checkpoint.wav` |
| Lever, PlateDown, PlateUp, GateMove, BlockScrape | `SFX/lever.wav`, `plate_down.wav`, `plate_up.wav`, `gate_move.wav`, `block_scrape.wav` |
| ShrineHum, ShrineRestore, BridgeGrow | `SFX/shrine_hum.wav`, `shrine_restore.wav`, `bridge_grow.wav` |
| BirdsScatter, DeerFlee | `SFX/birds_scatter.wav`, `deer_flee.wav` |
| UiClick, ChapterComplete | `SFX/ui_click.wav`, `chapter_complete.wav` |
| Music | — (none) |

## UI (`Assets/Art/UI`)

| Asset | Size | 9-slice border (L,B,R,T) | Status |
|---|---|---|---|
| `button_frame.png` | 320×96 | 40, 40, 40, 40 | P |
| `divider.png` | 512×32 | — | P |
| `heart_empty.png` | 96×96 | — | P |
| `heart_full.png` | 96×96 | — | P |
| `icon_feather.png` | 128×128 | — | P |
| `icon_flower.png` | 128×128 | — | P |
| `icon_pause.png` | 128×128 | — | P |
| `panel_frame.png` | 192×192 | 48, 48, 48, 48 | P |
| `pill_frame.png` | 256×96 | 48, 40, 48, 40 | P |
| `slider_fill.png` | 256×24 | 12, 12, 12, 12 | P |
| `slider_knob.png` | 64×64 | — | P |
| `slider_track.png` | 256×32 | 16, 16, 16, 16 | P |
| `toggle_box.png` | 64×64 | — | P |
| `toggle_check.png` | 64×64 | — | P |

## Generated Unity assets (by `Mahua Tree ▸ Build All Content`)

| Asset | Path | Overwritten on rebuild? |
|---|---|---|
| Movement config | `Assets/Settings/TravellerMovement.asset` | No (tuning preserved) |
| UI theme | `Assets/Resources/UiTheme.asset` | Only empty slots are filled |
| Traveller clips + animator | `Assets/Animations/Traveller/` | Yes (in place, GUIDs kept) |
| Materials | `Assets/Materials/TerrainSoil.mat`, `TerrainGrassEdge.mat`, `ParticleSoftDot.mat` | Texture/shader refreshed |
| Sound library | `Assets/Resources/SoundLibrary.asset` | Only cues with no clips are filled |
| Prefabs | `Assets/Prefabs/Player/Traveller`, `Gameplay/{MahuaFlower,Feather,Checkpoint}`, `Environment/{BranchPlatform,Vine,MovingLog,Thorns}`, `Puzzles/{Lever,PressurePlate,BambooGate,PushableBlock,PatternShrine}`, `Wildlife/{Deer,BirdFlock}` | Yes (in place) |
| Scenes | `Assets/Scenes/MainMenu/MainMenu.unity`, `Assets/Scenes/Chapter01/Chapter01.unity`, `Assets/Scenes/Testing/MovementGym.unity` | Yes, fully regenerated |

## Missing (needed before Milestone 2 sign-off)
| Asset | Notes |
|---|---|
| Display + body fonts | Licensed (e.g. SIL OFL) serif matching the concept title; assign in UiTheme |
| Final audio | Placeholders exist for every cue; footsteps on wood/leaves/water surfaces still missing; no music |
| Chapter 1 tiles: roots, stone, rock faces | Terrain still uses the generic soil fill + grass edge |
| More faded/restored pattern variants (trees, rocks, walls) | Signature mechanic; motifs [REVIEW] |
| Storykeeper (owl) | Not in Chapter 1 yet; role [REVIEW] |
| Sprite atlases | Create in M2 for draw-call batching |
