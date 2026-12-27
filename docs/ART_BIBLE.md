# Art Bible

> **Since 27 Dec 2026 the environment follows [VISUAL_EVOLUTION.md](VISUAL_EVOLUTION.md).** Nature is painted without line or
> pattern; ornament is kept for the Mahua, characters, animals and landmarks. Rules below about pattern apply to those.

## 1. Reading the references

`concept_sheet_v2.webp` is the current reference; `concept_sheet_v1_baghdev.webp` is the only one showing Baghdev.

| What makes it work | Our rule |
|---|---|
| Limbs, trunks and hills are built of long bands filled with dots, dashes, leaves | **Lanes:** anything that grows is split into bands running *with* the growth |
| Dots wrap round the body of an animal | **Contours:** pattern follows the form, never a flat texture laid on top |
| Deep teal night, warm terracotta and gold figures | Cool, light, hazy background; dark rich path; warm characters |
| Pale cut-paper edge round figures | Characters carry an ivory outline. Nothing else does. |
| Two-tone leaves with pale veins | Every leaf has a light and a dark half |
| Large kohl-lined eye in profile | The Traveller's defining feature |
| Glow used sparingly | Only living things that matter glow: flowers, motes, restored patterns |

The sheets differ: v2 shows a guardian deer, a Bamboo Maiden and a River Spirit; v1 shows Baghdev, an
owl Storykeeper and a Bamboo Guardian. The cast is an open question in the design document.

## 2. Colour

| Forest | Teal | Terracotta | Ochre | Mustard | Ivory | Bark |
|---|---|---|---|---|---|---|
| #244C38 | #153C3B | #B95132 | #C28B38 | #D6A23C | #E9D9B8 | #34271F |

Working mixes (in `kit.py`): red #A63224, rust #7C2C1E, leaf #5E7E35, moss #355C33, cream #FBEEC4, ink #1C1310.
Shadows lean teal, lights lean gold. Never pure black, white or grey, except bark that has *lost* its memory.

**Colour is story.** Healthy = full pattern colour. Fading = the pattern is still there, drained to
dry bark. Restoring returns colour first, then leaves, then flowers.

## 3. Light and line
- Light comes from the upper right in every asset.
- Ink line 5 to 6.5 px on characters, 2.5 to 4 px on leaves (at source size). Slight dry-brush grain in every fill.
- Dots are never perfect: size varies up to about 20%, positions wander slightly, as a hand would.

## 4. The Traveller
Full specification: [characters/TRAVELLER.md](characters/TRAVELLER.md)

![Traveller](../art/concepts/traveller/1_turnaround.webp)

- **Recognised by:** high bun with red tie, woven basket of leaves, long trailing scarf, ringed staff.
- About 3.4 heads tall (large head for expression). On screen: about 233 px with bun.
- Terracotta tunic with sprig motif, mustard sash, banded hem, striped leggings, bare feet, one anklet per foot and two bangles.
- A 17-joint puppet plus scarf bones. Scarf, bun, basket and skirt move separately so they can trail and settle.

## 5. Baghdev (direction approved 27 Dec 2026)
Full specification: [characters/BAGHDEV.md](characters/BAGHDEV.md)

![Baghdev](../art/concepts/baghdev/1_turnaround.webp)

- A real tiger first: long back, heavy shoulder, low head. Shoulder a little above the Traveller's head (277 px).
- Stripes stay true to life; dot rows and fine lines echo each stripe in the space between.
- Calm: closed mouth, slanted amber eye under a heavy lid. No bared teeth, no ornaments.
- The white spots on the ears are natural tiger markings.
- **Left out on purpose:** the ring of light around the tiger in sheet v1, which could read as sacred imagery.

## 6. The Mahua
![Mahua](../art/concepts/mahua_tree.webp)

- **Five ribbons, one tree:** each root continues through the trunk and becomes a limb.
- True to the species: leaves in whorls at twig ends, fleshy cream flowers hanging mouth-down beneath. Sheet v2
  shows open star-shaped flowers; v1 and nature agree on hanging bells, so we use those.
- States share one skeleton: bloom, fading, bare. About six Travellers tall.
- Its hanging flower is the emblem for logo, collectibles and interface.

## 7. Environments
Layers and light are described in [VISUAL_EVOLUTION.md](VISUAL_EVOLUTION.md).

| Chapter | Key |
|---|---|
| 1 Fading Bloom | gold air, olive shade; old places in ember and teal |
| 2 River's Memory | deep teal, silver-green water |
| 3 Bamboo Realm | yellow-green, long verticals |
| 4 Spirit Woods | indigo night, gold line drawings |
| 5 Lost Patterns | terracotta dark, painted walls |
| 6 Heart of the Mahua | violet dusk to full gold bloom |

## 8. Asset specification

| Type | Source | Exported | Format |
|---|---|---|---|
| Traveller | 1900x1760 canvas | one third (shown at half) | WebP with alpha |
| Baghdev | 2700x1560 canvas | 0.6 (shown at half) | WebP with alpha |
| Parallax layer | 4096x1800 | 1:1 | WebP; sky opaque |
| Landmark | up to 2860x2330 | 0.6 | WebP with alpha, one file per state |

Names: `subject_part_state.webp`, lower case. Feet or root line is always a known constant in the source file (`FEET`, `GROUND`).

**Checklist for every asset:** recognisable as a silhouette; light from upper right; pattern follows
form; palette only; clean alpha edge; seen in the engine beside the Traveller.

## 9. Gond art and respect
Our work is *inspired by* Gond painting; it is not Gond painting, and should not be sold as such.
Dots, dashes and lanes here are our own generic marks. Many Gond artists have a personal signature
infill: we must not copy one. Before release I recommend commissioning Gond artists, paid and credited,
for Baghdev, the restored patterns of Chapter 5 and the final tree.
