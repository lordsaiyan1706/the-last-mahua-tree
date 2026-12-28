# Art direction

**Decided by the lead, 28 Dec 2026: the forest is vibrant and moody at the same time.** The painted golden forest of Chapters 1 to 4 is the style of the game. A quieter, greyer version was tried on 27 Dec and turned down; it is in the history at commit b7781fb.

| | |
|---|---|
| Light | strong sunbeams, warm gold near the sun, deep rich colour away from it |
| Colour | each place has its own: gold, jade, bamboo green, storm blue, violet dusk, teal ruins, ember heart, dawn |
| Colour returns | plants and earth are grey until she walks there, then the colour wakes. In Chapters 5 and 6 it stays only near her, or while she remembers |
| Dark | black earth and black leaves before the camera give the mood; never grey air |
| The girl | third design (`art/studio/wanderer.py`): the second one's proportions and shawl, painted with the first one's depth and colour |
| Clutter | nothing springs up round her any more (removed at the lead's request); only the colour wakes |

Made in: `game/shaders/depth.gdshader`, `air`, `rays`, `vignette`; `Stage.forest()` in `art/studio/stage.py`; colours at the top of each `chapterN.gd`.
