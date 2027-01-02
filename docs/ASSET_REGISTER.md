# Asset Register

Status: **Concept** (design to approve) · **In engine** (exported, seen working) · **Planned**.
Nothing here is called final until it has been approved and used in a playable level.
Sources are in `art/studio/`, files in `game/assets/`.

## Made

| Asset | Category | Size | Status | Source | File | Animation | Used in |
|---|---|---|---|---|---|---|---|
| Traveller, standing | character | 633x587 | In engine, design specified | `traveller.py` | `characters/traveller/traveller_standing.webp` | still picture for reference | none |
| Baghdev, standing | character | 1620x936 | Design specified, direction approved | `baghdev.py` | `characters/baghdev/baghdev_standing.webp` | puppet, 19 joints and tail bones (designed) | none |
| Traveller, parts | character | 1024x768 atlas | In engine | `traveller.py`, `export_puppet.py` | `characters/traveller/traveller_parts.webp`, `.json` | 9 movements in `puppet.gd` | forest |
| Hanging vine | prop | 150x900 | In engine, test piece | `export_puppet.py` | `environment/forest/vine.webp` | none | forest |
| Mahua wood | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_wood.webp` | colour fade shader | forest |
| Mahua crown, back leaves | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_crown_back.webp` | wind | forest |
| Mahua leaves, bloom | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_leaves_bloom.webp` | wind, fade | forest |
| Mahua flowers | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_flowers.webp` | wind, fade | forest |
| Mahua dry leaves | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_leaves_fading.webp` | wind, fade | forest |
| Forest sky | background | 4096x1800 | In engine | `forest.py` | `environment/forest/sky.webp` | none | forest |
| Forest far trees | background | 4096x1800 | In engine | `forest.py` | `environment/forest/far.webp` | slight wind | forest |
| Forest mid trees | background | 4096x1800 | In engine | `forest.py` | `environment/forest/mid.webp` | wind | forest |
| Forest ground | terrain | 4096x1800 | In engine | `forest.py` | `environment/forest/ground.webp` | none | forest |
| Plants, ferns, stones | props | 4096x1800 | In engine, one sheet | `forest.py` | `environment/forest/plants.webp` | wind | forest |
| Front leaves | foreground | 4096x1800 | In engine | `forest.py` | `environment/forest/front.webp` | parallax | forest |

All files are WebP; all have transparency except the sky.

The current forest's pieces are listed in [VISUAL_EVOLUTION.md](VISUAL_EVOLUTION.md#8-the-pieces). Entries above marked forest belong to the first version, kept for comparison.

## Chapter 1
All made by `chapter1.py`, in `environment/chapter1/`, in engine.

| Pieces | Type | Notes |
|---|---|---|
| `ground_00` to `ground_22` | terrain | 1024 px wide, join invisibly |
| `platform_0 1 2`, `bridge`, `gate`, `vine_0 1`, `stone` | gameplay | natural; the bridge carries one ornamented thread |
| `pattern_asleep`, `pattern_awake`, `crook`, `crook_light` | interaction | two states each |
| `spring` | gameplay | the bouncing mushroom; ornamented so it reads as something that acts |
| `scarf_asleep`, `scarf_awake` | interaction | the stone that wakes her scarf |
| `flower`, `feather` | collectibles | ornamented |
| `deer` | animal | 9 frames, ornamented: graze, stand, alert, run |
| `birds` | animal | 4 frames: perch and wing beats |

## Chapter 2
All made by `chapter2.py`, in `environment/chapter2/`, in engine: `lotus` (5 stages), `mahua_root`, `wellwall`, `wellroot`, `elder` (the old fish, 3 frames), `ground_00` to `ground_25`, `fish` (2 kinds, 3 frames), `turtle` (3 frames),
(`banyan/`: `root_0 1 2`, `limb_0 1`, `bough`, by `banyan.py`, 0.68), `raft`, `snag`, `lily_0 1`, `reed_0 1`, `river_asleep`, `river_awake`. Fish and turtle are ornamented; the rest is natural.

## The village
All made by `village.py`, in `environment/village/`: three homes, each as clay and as paint; a great wall painting in five layers; 12 figures of people;
cow, hens, pots, grain store, mats, fence, cot, shed, lamp; seven stretches of ground with their painted border.

## What the Fade has made
`foes.py`, in `environment/foes/`: `husk` (5 frames), `moth`, `pike` (3 each), `choked` with heart and arm, `thorn`, `slash`, `butterfly`.

## Chapter 3
`chapter3.py`, in `environment/chapter3/`: ground, `clump_0 1 2`, `crown_0 1` with distance copies, `pole`, `tip`, `rope`, `deck_0 1`, `fallen`, `painted_cane`,
`stalk` (3 frames), `pale_moth` and `bright_moth` (4 frames each).

Signs of the ways into other levels: `environment/ways/` by `ways.py` (28 Dec 2026).

The Water Stairs: `environment/stairs/` by `water_stairs.py` (28 Dec 2026).

The Night Garden: `environment/garden/` by `night_garden.py` (28 Dec 2026).

The Stepped Well: `environment/well/` by `well.py` (28 Dec 2026).

Gond colour: `environment/gond/` (20 pieces) by `gond.py`; bands on bark, earth and ruins by the same (28 Dec 2026). The lead's two reference sheets are in `art/concepts/direction`: origin to confirm.

Touch: `reach_0..2`, `touched`, `pat` by `sound.py` (28 Dec 2026).

Sound: 58 files in `game/assets/sound/`, all from `sound.py`: 17 looping beds and 41 short pieces, two of them music for the opening (`prologue` is the one in use).

Story between the chapters: `environment/story/` by `story.py` (the unfinished wall, its chalk drawing, river, bamboo and its patterns, moth, three small pictures, grandmother, little girl, boy, brush and bowl).

Voice: 48 lines `voice_*`, the storyteller, cut and otherwise unaltered by `voice.py` from `art/voice/*.mp3`. ElevenLabs, voice "Vedant - Deep, Warm, Expressive". Since 0.28 every line comes from the paid Starter plan; `opening.mp3` and `chapter3.mp3` are the first takes from the free plan, **not cleared for sale** and no longer in the game. `chapter2.mp3`, `chapter4.mp3`, `story_a.mp3`, `story_b.mp3`: paid Starter plan.

Songs: `theme`, `spirit`, `dance`, `ride`, `hum`, `prologue`, `story_2` to `story_7`, made by `songs.py` from `art/music/*.mp3`. ElevenLabs Music v2.5, paid Starter plan (28 Dec 2026). Confirm the terms before release.

Font: Alegreya (SIL Open Font License, included).

## Design references (for people, not loaded by the game)

Seven boards per character in `art/concepts/traveller/` and `art/concepts/baghdev/`, made by `art/studio/boards.py`.
The approved originals are in `art/concepts/v1_approved/`. These boards are **not** sprite sheets.

## Planned

| Group | Assets | Milestone |
|---|---|---|
| Baghdev | exported parts; idle, breath, tail, eyes, walk | 2 |
| Settlement | huts, fences, daily objects **[REVIEW]** | 3 |
| Wildlife | fish, others per chapter | 6 |
| Objects | moving platform, rope | 5 |
| Interface | drawn frame and buttons, chapter select, settings | 5 |
| River, bamboo, spirit woods, caves | per chapter | 6 |
| Sound | wood and stone footsteps, more music | 5 to 7 |

## Living forest
Made by `bloom.py`, in `environment/bloom/`, in engine: `sprouts` (7 plants and the song bud), `bird`, `butterfly`, `deer`, `fish` (creatures of light). Sounds by `sound.py`: `morning`, `insects`, `leaves`, `sing`; `dark` (the night's voices), `pick`; by `theme.py`: `theme` (title song).

## Chapter 4
Made by `chapter4.py`, in `environment/chapter4/`, in engine: `ground_*`, `bough_0`, `bough_1` (outlines in dots), `step_0` to `step_2` (steps of light), `moonflower` (2 frames), `moonstem`.

## Baghdev in motion
Made by `baghdev_moves.py` from the approved rig, in `characters/baghdev/`, in engine: `walk` (20 frames), `stand` (6 expressions and 3 views), `moves.json`.

## Second art direction, 28 Dec 2026
| | Made by |
|---|---|
| The Traveller, third design (cream dress, 0.87), `characters/traveller/maiden.webp` | `maiden.py`, faces from `wanderer.py`, laid out by `export_maiden.py` |
| Old settlement, `environment/chapter5` | `chapter5.py` |
| Heart, balance, inside of the tree, great bough, `environment/chapter6` | `chapter6.py` |
| Sounds `mist`, `ting_0` to `ting_7`, `far_0` to `far_4` | `sound.py` |

All our own; no outside pictures or recordings.

## App icon, 28 Dec 2026
| | From |
|---|---|
| `icon.png`, `icon_android.png` | two pictures supplied by the project lead (`art/concepts/icon`), cut by `icon.py`. They replace the deer of light. **To confirm by the lead:** how they were made and that they may be used commercially; stores can ask |
| `icon_android_mono.png` | outline of the Traveller, our own (`icon.py`) |

## The Lamp Road and The Ridge of Winds, 29 Dec 2026
| What | Where from |
|---|---|
| `game/assets/environment/lamps`, `ridge` | painted by `art/studio/lamp_road.py` and `ridge_of_winds.py`, our own code and patterns |
| Effects `root_up_*`, `root_down`, `lid_*`, `post_light`, `briar`, `ridge_wind`, `gust`, `screen`, `canes_bow`, `canes_sing`, `grass_*`, `wood_*` | ElevenLabs sound effects v3, paid Starter plan; recordings in `art/sfx`, prepared by `art/studio/sfx.py` |
| The forest library: `moss_*`, `leaf_*`, `stone_*`, `land_*`, `drip_*`, `twig_*`, `basket_*`, `flock_*`, `langur_*`, `peafowl_*`, `snort_*`, `song_*`, `scarf_open`, `roots_grow`, `gate_sink`, `dust`, `wade_*`, `clack_*`, `owl_*`, `call_*`, `lotus`, `stone_drag`, `near_thunder_*`, `far_thunder_*`, `joint_*`, `heart_open`, `remember_in`, `remember_out`, `air_*` | ElevenLabs sound effects v3, paid Starter plan, 29 Dec 2026; every prompt in `art/sfx/prompts.json`, recordings in `art/sfx`, prepared by `art/studio/sfx_forest.py`. All sounds, measured: [SOUND_REGISTER.md](SOUND_REGISTER.md) |
| `environment/front/*` | our own, `art/studio/front.py` |
| `village/mural_worn` | our own, `village.py`; `chapter6/cloud_*`, `heart_*`: our own, `chapter6.py` |
| Voice `voice_l_*`, `voice_r_*` | the same storyteller, paid Starter plan, only cut: `art/voice/lamp_road.mp3`, `ridge.mp3` |
| Music `story_l`, `story_l_end`, `story_r`, `story_r_end` | cut from the lead's own songs (`art/studio/songs.py`), nothing new generated |
| `game/assets/environment/ridge/sky_*`, `range_*`, `forest_*`, `slope_*`, `knoll_*`, `lens_*` | painted by `art/studio/highland.py`, our own code |
| `game/assets/environment/story/road`, `homes`, `flame`, `high`, `wind_rows`, `dancer`, `cloth` | painted by `art/studio/story_more.py`, our own code and marks |

## Small lives and new music, 0.32, 29 Dec 2026
| What | Where from |
|---|---|
| `game/assets/environment/life/*` (kingfisher, dragonfly, night moth) | painted by `art/studio/small.py`, our own code |
| Music `chase`, `battle`, `wall` | ElevenLabs Music v2.5, paid Starter plan; recordings in `art/music`, prepared by `art/studio/songs.py`. Eight takes were made, three are used |
| Music `returns` | cut from the lead's own title song |

## The dry year, 0.34, 29 Dec 2026
| What | Where from |
|---|---|
| `environment/story/steps`, `pool`, `well_full`, `into`, `one_flower`, `young_jar`, `bud`, `corner`, `corner_well` | painted by `art/studio/story_well.py`, our own code and marks |
| Voice `voice_w_0` to `voice_w_4` | the same storyteller, eleven_v4, paid Starter plan, only cut: `art/voice/well.mp3` |
| Music `story_w` | cut from the lead's own songs |

## The hidden house, 0.40, 30 Dec 2026
| What | Where from |
|---|---|
| `environment/old_house/old_house`, `old_mural`, `card` | painted by `art/studio/old_house.py`, our own code, after a reference picture of the lead's for composition only |
| `environment/chapter1/ground_w0` to `w4` | `art/studio/chapter1_west.py` |

## The breathing hollow, 0.37, 29 Dec 2026
`environment/chapter1/mouth`: `art/studio/chapter1.py`. The roots across the way are the gate of the old vault.

## The view from the crown and the hollow root, 0.35, 29 Dec 2026
| What | Where from |
|---|---|
| `environment/view/crowns_*` | painted by `art/studio/view.py`, our own code (the seven small places were taken out in 0.36) |
| `environment/chapter6/pipe_*`, `knot`, `seed_*` | painted by `art/studio/chapter6.py`, our own code |

## The title screen, 29 Dec 2026
| What | Where from |
|---|---|
| `art/reference/title_screen.png` | the lead's own picture. **Its origin must be recorded here before a sale (who or what made it, and under which terms)** |
| `art/reference/title_pose.png`, `title_plate.png` | two edits of it, ElevenLabs image editing (GPT Image 2.5 Sunburst), paid Starter plan: the girl at the roots with a flower; the picture without words |
| `game/assets/ui/title/*` | put together by `art/studio/title.py`. Only she and the forest behind the words come from the edits; everything else is the lead's picture. The flower in her hands is one of the tree's own, from the same picture |

## The 17 old voice lines, recorded again, 29 Dec 2026
`art/voice/opening_paid.mp3` and `chapter3_paid.mp3`: the same voice, model and script as `opening.mp3` and `chapter3.mp3`, made on the paid Starter plan, so cleared for sale. **In the game since 0.28, chosen by the lead.** The cuts, also in `art/studio/voice.py`:
- opening: 0 (0.09 to 5.44), 1 (6.78 to 10.80), 2 (11.75 to 16.37), 3 (17.50 to 21.51), 4 (22.49 to 25.43), 5 (26.43 to 28.38), 6 (29.16 to 32.53), 7 (33.40 to 36.00), 8 (37.02 to 39.15), 9 (40.01 to 43.01)
- chapter3: 3_0 (0.10 to 5.72), 3_1 (6.96 to 13.10), 3_2 (14.13 to 15.21), 3_3 (16.38 to 23.57), 3_4 (24.66 to 30.05), 3_5 (30.92 to 35.32), 3_6 (36.05 to 39.27)

ElevenLabs' help page (read 29 Dec 2026): what was made outside a paid subscription cannot be sold, also not after upgrading. Its music terms (9 Oct 2026) allow Starter music in an "Indie Game": under $500,000 revenue in all, made or published by somebody with under $1,000,000 from games in the last financial year; not on streaming services. Read both again before release.

## Added in 0.43
Animals of Chapter 1: 21 field recordings from India (iNaturalist, CC BY 4.0 and CC0), listed one by one in [CREDITS.md](CREDITS.md) and `art/wild/book.json`. They may be sold in the game as long as the names stay in the game (Settings, Credits). Music and other sounds of Chapter 1: ElevenLabs, paid Starter plan, `art/sfx/prompts.json`.

## Added in 0.44
| Files | Made by |
|---|---|
| `game/assets/environment/watcher/*` | `art/studio/watcher.py`, painted by our own code after a picture the lead gave. The picture itself is not in the game or the repository. The lead made it with AI (said 30 Dec 2026); which tool and plan is not noted yet. Before sale: check that tool's terms, and that it is not close to a known painting **[REVIEW]** |
| `game/assets/environment/chapter5/hall.webp`, `seen_0.webp`, `seen_1.webp` | `art/studio/chapter5.py`, our own code |

Taken out: `foes/bark.webp`, the dead bark the old Watcher was made of.

Added in 0.46: `chapter5/together.webp`, `together_art.webp` (`together()` in `art/studio/chapter5.py`), with `art/studio/watcher_pose.webp`, a picture of the game's own Watcher. All our own code.

Added in 0.90, all our own code: `game/assets/environment/nest/` (`art/studio/nest.py`, `hornbill.py`), `deep/` (`deep.py`), `lookout/` (`lookout.py`); the basket and its flowers in `maiden.webp` (`maiden.py`, `export_maiden.py`).
