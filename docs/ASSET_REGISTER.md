# Asset Register

Status: **Concept** (design to approve) · **In engine** (exported, seen working) · **Planned**.
Nothing here is called final until it has been approved and used in a playable level.
Sources are in `art/studio/`, files in `game/assets/`.

## Made

| Asset | Category | Size | Status | Source | File | Animation | Used in |
|---|---|---|---|---|---|---|---|
| Traveller, standing | character | 633x587 | In engine, design specified | `traveller.py` | `characters/traveller/traveller_standing.webp` | puppet, 17 joints and scarf bones (designed) | look_dev |
| Baghdev, standing | character | 1620x936 | Design specified, direction approved | `baghdev.py` | `characters/baghdev/baghdev_standing.webp` | puppet, 19 joints and tail bones (designed) | none |
| Mahua wood | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_wood.webp` | colour fade shader | look_dev |
| Mahua crown, back leaves | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_crown_back.webp` | wind | look_dev |
| Mahua leaves, bloom | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_leaves_bloom.webp` | wind, fade | look_dev |
| Mahua flowers | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_flowers.webp` | wind, fade | look_dev |
| Mahua dry leaves | landmark | 1716x1398 | In engine | `mahua.py` | `environment/mahua/mahua_leaves_fading.webp` | wind, fade | look_dev |
| Forest sky | background | 4096x1800 | In engine | `forest.py` | `environment/forest/sky.webp` | none | look_dev |
| Forest far trees | background | 4096x1800 | In engine | `forest.py` | `environment/forest/far.webp` | slight wind | look_dev |
| Forest mid trees | background | 4096x1800 | In engine | `forest.py` | `environment/forest/mid.webp` | wind | look_dev |
| Forest ground | terrain | 4096x1800 | In engine | `forest.py` | `environment/forest/ground.webp` | none | look_dev |
| Plants, ferns, stones | props | 4096x1800 | In engine, one sheet | `forest.py` | `environment/forest/plants.webp` | wind | look_dev |
| Front leaves | foreground | 4096x1800 | In engine | `forest.py` | `environment/forest/front.webp` | parallax | look_dev |

All files are WebP; all have transparency except the sky.

## Design references (for people, not loaded by the game)

Seven boards per character in `art/concepts/traveller/` and `art/concepts/baghdev/`, made by `art/studio/boards.py`.
The approved originals are in `art/concepts/v1_approved/`. These boards are **not** sprite sheets.

## Planned

| Group | Assets | Milestone |
|---|---|---|
| Traveller | exported parts; idle, walk, run, jump, fall, land, climb, interact | 2 |
| Baghdev | exported parts; idle, breath, tail, eyes, walk | 2 |
| Forest pieces | individual plants, rocks, branches, vines, root bridges, ledges, slopes | 3 |
| Settlement | huts, fences, daily objects **[REVIEW]** | 3 |
| Wildlife | deer, birds, fish | 3 |
| Objects | flower, feather, marker, switch, door, moving platform, rope | 3 |
| Interface | menu, frame, buttons, counters, pause, chapter select, settings | 3 |
| River, bamboo, spirit woods, caves | per chapter | 6 |
| Sound | ambience, footsteps, music | 5 to 7 |
