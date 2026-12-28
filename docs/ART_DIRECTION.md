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
