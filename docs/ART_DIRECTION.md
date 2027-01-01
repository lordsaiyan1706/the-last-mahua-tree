# Art direction: painted gouache

**Set by the lead, 28 Dec 2026**, with a key picture (`art/concepts/icon/icon_wide.png`) and an asset reference sheet (`art/concepts/direction/asset_reference.png`). Both are targets for style. Every piece in the game is our own drawing; nothing is cut out of the pictures.

## The rules every piece follows
| | |
|---|---|
| Paint | opaque, flat, angular dabs that follow the form. Never a gradient, a filter or a clean vector edge |
| Light | from the upper right, in about five clear steps. Shadow is dark warm brown, never black, never blue. The lit edge catches gold |
| Line | almost none: a thin broken brown contour, only on made things and creatures |
| Colour | deep green, olive, earth brown, terracotta, burnt orange, amber light, cream Mahua flowers. Night, river and bamboo keep their own air over the same paint |
| Leaves | large enough to be read one by one, each with a lit half and a shaded half |
| Ground | a deep cushion of moss and grass with small flowers; red-brown earth beneath, roots breaking through |
| Asleep, awake | where she has not been the paint lies in shade (80% of its colour); where she walks it wakes into full light |
| Marks | rows of dots, dashes, lines, triangles and diamonds in the colours of Gond walls: [GOND_ART.md](GOND_ART.md) |
| Not | plants that spring up round her; grey air; excessive glow |

## Light and room (0.70, the lead's four pictures)
1. **She** is seen first, then what can be used, then the forest. Her red is the strongest red in any picture.
2. **Dark is the ground, light is the event.** Deep green and teal behind; amber on the upper edges of moss and bark; one or two shafts of sun, never a curtain of them.
3. **Empty places are part of the picture.** A thing that adds nothing to mood, story or play is left out.
4. **Far things are shapes**: one tone, soft, no detail. Detail belongs to the plane she walks on.
5. **Paint is rare.** Gond marks are on great trees, bridges, thresholds, houses and story stones, so that they are noticed.
6. Never a dark sheet over the picture: the paint itself is dark.

## The forest is the wall (0.76)
Asked for by the lead on 1 Jan 2027, with a film of *Ori and the Blind Forest* and two remarks: the playable forest "does not look like the walls", and "a red-orange girl on orange-lit ground, with every surface equally bright".

Measured: half of an Ori picture is darker than 0.06 to 0.16 and 2 to 10 % of it is bright. Ours: 0.27 to 0.31 and 25 to 40 %.
1. **Heavy things are dark inside and lit at the edge.** Earth, by how deep it lies under its surface (`land_map`, made from the level's own ground line); bark, on the side of the sun; logs, on top; crowns, leaf by leaf (`mass` in `src/flora.gd`, `shaders/depth.gdshader`).
2. **The fire in the brown is hers alone.** Red is taken out of bark, earth and crowns. A pale light goes with her.
3. **In the dark lie rows of dots**, as on her grandmother's walls: along the ground, and up the trees with their bends. Light brings them out: hers, a lamp's, and a ring that runs outward when she lands. Far off they are only a breath.
4. **Nothing is drawn behind her.** A line of dots along her leaps and the swing of her staff was in 0.76 only; the lead had it taken out.
5. **Each level has an air of its own** (`RECIPES` in `src/world.gd`): gold, violet, river green, wet moss, bamboo, open sky, dusk, moon, plum, dust, night blue. None is red or orange.
6. **Not near Baghdev**, and not in the scenes on the wall: both are as they were.

## Depth, from far to near
Air, Hills (.90), Distance (.80: round trees), Far (.56: trees and stems), Near (.26: stems, crowns, thickets), the way she walks, then dark leaves against the lens. Each plane has less air over it than the one behind.

## The brushes
| | |
|---|---|
| Bark, roots, earth | `Layer.tube`, `Layer.brushed` in `painterly.py`; `Earth` in `chapter1.py` |
| Leaves, plants, flowers | `foliage`, `plant`, `one_leaf`, `posy`, `touch` in `painterly.py` |
| Made things, creatures | `shape`, `leaf`, `blossom` in `kit.py` |
| The girl | `gouache.py`, used by `wanderer.py` |

Collision, movement and level layout come from the same lines as before; the paint was changed, not the places.

History: the grey version (27 Dec) was turned down; the golden painted forest before this one is commit 641f78b.
