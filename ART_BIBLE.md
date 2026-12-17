# Art Bible — The Last Mahua Tree

The concept sheet (`docs/reference/concept_sheet.webp`) is the primary visual specification.
This document turns it into rules that every asset can be checked against.

![Concept sheet](docs/reference/concept_sheet.webp)

## 1. Reading the reference

| Panel | What it establishes | How it translates into the game |
|---|---|---|
| **Hero composition**: Traveller faces a patterned tiger under a flowering Mahua, waterfalls behind | The emotional centre: smallness of the Traveller, majesty and calm of the tiger, warm magical light | The Chapter 4 encounter and the Chapter 6 ending are staged as wide camera-zone shots with the tree as a landmark. Never a flattened background image. |
| **Key characters** (Traveller, Baghdev, Storykeeper owl, Bamboo Guardian) | Silhouettes, costume colours, pattern density | Character sheets in §4; each becomes a sprite rig or frame set, not a cut-out of the sheet |
| **Chapter journey** (6 thumbnails) | Distinct palette key per chapter | Chapter colour keys in §5 |
| **Gameplay strip** (forest run, underwater, bamboo mechanisms, tiger by night) | Readability: character mid-value warm against cooler, darker backgrounds | Value structure rules in §3 |
| **Art & visual style** swatch | Dense dot fills, bands of stripes, leaf/feather motifs | Pattern vocabulary in §2 |
| **Colour palette** (six swatches) | The core palette | §3 (seven colours: the six plus dark bark, which the sheet uses everywhere in outlines) |
| **Environment concepts** | Forest, waterfall, bamboo, cave, moonlit forest | Layer breakdowns in §5 |
| **UI reference** | Heart strip in an ornate pill; flower and feather counters; round pause button | Implemented in `HudController` + `Assets/Art/UI` |

**Ambiguities, and the proposals made (not claims about tradition):**
- The sheet is painterly with soft lighting; Gond painting is typically flat colour with patterned fills and no cast shadows. *Proposal:* flat, patterned shapes for **objects** (Gond vocabulary), with **atmosphere** (haze, light shafts, glow) only in the background layers and lighting. Characters stay flat and patterned.
- The tiger's markings in the sheet mix stripes with dot-and-line infill. *Proposal:* body as large flat shapes, stripes rendered as bands filled with dots and short lines, never photographic stripes. Final design **[REVIEW]**.
- The owl and Bamboo Guardian are new characters. They're designed in the same vocabulary and labelled as original.

## 2. Pattern vocabulary (Gond-inspired)

Drawn from widely documented features of Gond painting (e.g. Pardhan Gond art): animals and trees as large outlined forms whose interiors are filled with repeated small marks. We
use these as a **visual grammar**, not as symbols with invented meanings.

| Element | Use | Rules |
|---|---|---|
| **Dots** (rows, staggered grids, rings) | Tunic, soil strata, leaves, hearts, UI borders | Dots follow the form (along veins, along stripes), never random noise. Size 1–3 % of the shape's width. |
| **Fine parallel lines / dashes** | Trunks, feathers, fish scales, water | Lines run with the growth direction of the form. |
| **Bands of alternating colour** | Tree trunks (terracotta/ochre/bark), tiger stripes, log carvings | 3–5 colour sequence, repeated. |
| **Leaf rosettes** | Canopies (each lobe a fan of pointed leaves with a central vein and dot rows) | No round "lollipop" canopies. |
| **Bold dark outline** | Every gameplay-plane object | Dark bark `#34271F`, 2–3 px at 1080p. Background layers use thinner, hazier outlines. |
| **Concentric dot circles / spirals** | Checkpoint stones, sky motifs, magic | Sparingly; reserved for "special" things. |

**Do not:** use generic "tribal" zig-zag clip-art, invent sacred symbols, or copy specific
artworks. When budget allows, commission Gond artists for the pattern library and credit them.

## 3. Colour

### Core palette

| Name | Hex | Role |
|---|---|---|
| Forest green | `#244C38` | Canopies, mid-ground |
| Deep teal | `#153C3B` | Sky, water, distance |
| Terracotta | `#B95132` | Traveller tunic, stripes, hazards |
| Ochre | `#C28B38` | Basket, bands, carved wood |
| Mustard | `#D6A23C` | Highlights, glow, UI accents, collectibles' light |
| Warm ivory | `#E9D9B8` | Dots, text, Mahua blossoms |
| Dark bark | `#34271F` | Outlines, soil, UI panels |

Support tones are tints or shades of these (see `Tools/ArtGen/gond.py`: NIGHT `#0E2424`,
MOSS `#3C683E`, LEAF `#5A8644`, SKIN `#8C5638`, CREAM `#F4E6B8`, WATER `#1F6B66`, …).

### Value and readability rules
1. **Background layers are darker and cooler** than the gameplay plane (teal haze increases with distance).
2. **The Traveller is the warmest, most saturated thing on screen** (terracotta + mustard) except collectibles.
3. **Collectibles glow** (mustard halo); background blossoms never glow and are drawn as small dull marks, so they are never confused with pickups. *(This was a real bug in the first pass, now fixed.)*
4. **Hazards use terracotta points on dark stems**: sharp silhouettes, never leaf-shaped.
5. Interactive objects (vines, branches, levers) get an ivory or mustard accent line that background props do not.
6. Foreground foliage is near-black green and only frames the bottom edge of the screen.

## 4. Characters

### The Traveller (implemented as placeholder puppet)
- Profile facing right; ~1.4 world units tall; collider 0.5 × 1.28 u.
- Dark hair in a bun with a red tie; warm brown skin; small mustard earring.
- **Tunic:** terracotta with an ivory staggered-dot fill, ochre hem band with dark terracotta triangles, dark belt with mustard line.
- **Trousers:** deep red-brown with ivory ankle wraps; dark sandals.
- **Scarf:** mustard with terracotta dots; trails behind and lifts with speed.
- **Basket:** ochre woven (cross-hatch), terracotta rim, dark strap.
- **Staff:** dark wood, mustard rings, ochre carved knob with a terracotta feather tuft. Stowed diagonally across the basket when climbing or swimming.
- Silhouette must read at 64 px tall: bun + basket + staff are the three identifiers.
- Animation list and frame counts: see ASSET_REGISTER.md.

![Traveller frames v0](docs/reference/traveller_frames_v0.png)

### Baghdev (Milestone 3; design **[REVIEW]**)
- Large: ~3.2 u long, ~1.6 u at the shoulder (about 2.3× the Traveller's length).
- Flat orange-terracotta body; stripes as dark bands filled with ivory dots and short mustard dashes; ivory belly and muzzle with dot rows; long tail with banded rings.
- Calm, half-lidded eyes; no bared teeth in any default state.
- Motion: slow weight shifts, tail curl, ear flicks, breathing. Walk cycle 12 frames; idle breathing 16; head turn; sit/lie; tail loop as a separate layer.
- Optional soft mustard aura when it appears, matching the halo in the reference.

### The Storykeeper (owl; original character)
Barn/eagle-owl hybrid silhouette, ochre and ivory with concentric dot rings around the eyes, terracotta feather tips. Perches; head-turn and blink animations.

### The Bamboo Guardian (original character)
Proposed: a figure in green-gold with bamboo-leaf patterns, carrying a bamboo pole tool. Design pending story role **[REVIEW]**.

## 5. Environments: chapter colour keys

| Chapter | Key | Accents | Atmosphere |
|---|---|---|---|
| 1 Fading Bloom | Forest green + deep teal | Terracotta/ochre trunks, ivory blossoms (few, fading) | Warm late light shafts; dust motes |
| 2 River's Memory | Teal + water greens | Ivory wave lines, ochre fish | Reflections, waterfall mist |
| 3 Bamboo Realm | Golden green + ochre | Mustard highlights, dark bark ropes | Vertical rhythm, depth haze in valleys |
| 4 Spirit Woods | Night teal + blue-green | Mustard glow flowers, ivory moon | Mist layers, glowing particles, 2D lights |
| 5 Lost Patterns | Terracotta + dark bark | Mustard/ivory painted walls | Torch/crack light, dust |
| 6 Heart of the Mahua | Mustard + forest green | Ivory blossoms everywhere, terracotta | Golden light, petals |

### Layer structure (every level)
| Layer | Parallax factor (x, y) | Sorting order | Content |
|---|---|---|---|
| Sky | 0.97, 0.92 | −100 | Gradient, light shafts, faint dot-circle motifs |
| Far trees | 0.82, 0.60 | −90 | Hazy silhouettes, low detail |
| Mid trees | 0.55, 0.35 | −80 | Patterned trees, dull blossoms, darkened by haze |
| Landmarks | 0 | −70 | Hero Mahua tree, ruins, waterfalls |
| Labels / decals | 0 | −60 | (Gym only) instructions |
| Terrain | 0 | 0–1 | TerrainShape fill + grass edge |
| Platforms / props | 0 | 4–6 | Branches, logs, vines, checkpoint stones, thorns |
| Traveller | 0 | 10 | |
| Collectibles | 0 | 20 | |
| Water | 0 | 30–31 | Translucent body + surface line (in front of the swimmer) |
| Particles | — | 40 | Dust, splash, motes |
| Foreground | −0.15, 1 | 60 | Dark ferns framing the bottom edge |

## 6. Asset specifications

| Type | Size / scale | Import |
|---|---|---|
| World scale | 128 px = 1 unit for tiles and props | PPU 128 |
| Character frames | 256 × 256 px, feet at y = 248, PPU 150 (~1.4 u tall) | Pivot (0.5, 0.03); bilinear; uncompressed |
| Parallax layers | 2048 × 1152 px, horizontally seamless, PPU 100 | Full Rect mesh, Repeat wrap, CompressedHQ |
| Tiling textures | Power-of-two, seamless on tiled axes | Full Rect, Repeat |
| UI | Authored for 1920×1080 reference; 9-slice borders listed in `art_manifest.json` | PPU 100 |
| Outline | 2–3 px at 1080p on gameplay objects | |

All import settings are data-driven: `Assets/Art/art_manifest.json` → `MahuaArtImporter`.
When replacing a placeholder with final art, keep the same path (or update the manifest entry).

## 7. Animation principles
- Hold key poses longer, in-betweens shorter (storybook feel).
- Squash & stretch on the Traveller is procedural (jump stretch 12 %, land squash up to 16 %), so drawn frames stay on-model.
- Secondary motion: scarf and staff tuft trail velocity.
- Animals never loop on an obviously repeating cycle; vary idle timing.

## 8. Consistency checklist (for every new asset)
- [ ] Uses only palette colours or their documented tints
- [ ] Dark bark outline on gameplay objects; interior patterned with dots/lines that follow the form
- [ ] Readable against both the darkest and lightest background of its chapter
- [ ] Doesn't resemble a collectible or hazard unless it is one
- [ ] Matches the world scale (128 px/u) and pivot conventions
- [ ] Culturally reviewed if it depicts Baghdev, deities, rituals or community motifs

## 9. Current state of the art
All sprites in `Assets/Art` are **procedural placeholders** generated by `Tools/ArtGen`
(Python + Pillow). They fix palette, proportions, layer structure and readability, and they
read as Gond-*inspired* vector art. They do **not** yet reach the hand-painted richness of
the concept sheet. Closing that gap needs an illustrator (ideally a Gond artist for patterns)
working to these specs. See ASSET_REGISTER.md.

![M1 art mock-up](docs/reference/m1_art_mockup.png)

### Milestone 2 additions (Chapter 1)
Huts, the bare Mahua, lever, pressure plate, pushable block, bamboo gate, pattern shrine
(faded / restored), root-bridge segments, interact prompt, deer (graze, alert, run), small
birds (perch, peck, three flight frames) and the Traveller's Push cycle (6 frames).
Puzzle props follow one rule: **anything you can use carries mustard**, which glows when
active (lit lever knob, glowing pressed plate, restored shrine). Static scenery doesn't.
The deer uses Gond-style body infill (dot field plus ochre bands); the gate sorts behind the
terrain so it vanishes into the rock as it opens.
**[REVIEW]:** hut depiction and the shrine motif are placeholders (see GDD §11).

![M2 Chapter 1 pieces](docs/reference/m2_chapter1_props.png)
