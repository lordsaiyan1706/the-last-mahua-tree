# Art direction, second version (28 Dec 2026)

Asked for by the lead: the atmosphere of *Planet of Lana* and *INSIDE*, with a central Indian forest of its own. Both are references for mood only; nothing of theirs is used.

## In one line
**Big quiet shapes, one sun behind them, mist for distance, a small girl with one red thing.**

## Rules
| | |
|---|---|
| Light | One sun, always behind the forest. A shape is dark; only the edges that face the sun are lit |
| Detail | Pulled together. Masses read before texture. Earth is dark inside and lit along its top |
| Distance | Four planes and hills. Each is paler, flatter and less coloured than the one before it |
| Colour | Deep green, olive, earth, charcoal, warm ochre. Red is hers alone (shawl). Bright colour is kept for the Mahua in bloom |
| Composition | The forest closes and opens: dense dark stretches, then wide mist with hills. Never evenly spaced |
| Lens | A stem, fronds or long grass pass right before the camera, never where she must see her feet |
| Camera | Further back than before: the place is large, she is small |
| Gond influence | Kept in the made things: the Mahua, stones, cut marks, creatures of light. The forest itself is painted as a forest |

## The country
Sal, saja and mahua forest of the Satpura hills: straight grey stems, buttressed old giants, climbers, seeding grass, ferns, bamboo, morning mist, low ridges.

## Where it is made
| | |
|---|---|
| Light on everything | `game/shaders/depth.gdshader` (rim, mass, mist, fading) |
| Sky, shafts, film grade | `air`, `rays`, `vignette.gdshader` |
| Trees, leaves, grass, hills, lens pieces | `art/studio/wild.py` |
| How the forest is composed | `Stage.compose()` in `art/studio/stage.py` |
| Colours of each place | the constants at the top of each `chapterN.gd` |

## Settings, Picture
*Fine* or *light*. Light draws at most 1080 lines, fewer veils of mist and no glow. Phones start on light.
