# Visual and cinematic direction

## The one decision that matters

**Make the forest belong to the wall.** The story scenes are Gond-inspired painting in earth colours, dots and hatching. The playable world is a soft painterly forest with patterns added on top. Closing that gap gives us a look no competitor can be mistaken for.

![Walls](images/opening.jpg)

This does not mean flat wall figures everywhere. It means:
1. Painted volume stays for ground and trunks, but **pattern becomes structure**: bark drawn as rows of hatching, canopy as dot clusters, water as the striped bands already used in the river scene.
2. Far layers go **flatter and more graphic**, closer to the wall. Near layers keep volume. Depth then comes from style as well as value.
3. **Restoration turns paint on**: grey, unpainted forest fills with pattern as she wakes it. That is our version of GRIS's colour, and it comes from our own story (a wall with an empty corner).
4. Use pattern with rest. Large calm areas make the dense ones read.

Before building all of it: repaint **one screen** of Chapter 1 both ways, show five people both, and let them choose. Before selling with the words "Gond art", follow [GOND_ART.md](../GOND_ART.md): paid, credited Gond painters and advice on the GI tag.

## Rules for readability

| Layer | Value and colour | Today |
|---|---|---|
| Girl | the only saturated red; a thin cool rim light | red-orange on orange |
| Things to touch | gold or turquoise, as now | compete with lit grass |
| Walkable edge | one bright crisp lip; body of cliff darker and desaturated | whole cliff is lit |
| Mid background | low contrast, cooler | warm, as busy as the foreground |
| Far | flat, graphic, pale | dark repeated trunks |
| Foreground | 1–2 dark silhouettes per screen, moving slightly | almost none |

## Colour script (one dominant per level)

| Level | Now | Proposed |
|---|---|---|
| 1 | orange-gold | honey gold draining to ash; keep |
| Lamp Road | near-black with orange | indigo night, small warm pools; lift the floor of black |
| 2 | green-gold | teal water, terracotta fish |
| Stairs | olive, tiled brick | ochre sandstone painted like a plastered wall |
| 3 | green | emerald, then rain blue; keep, it works |
| Ridge | gold to red dusk | keep; the best grade in the game |
| 4 / Garden | navy and lime | blue night with one pale moon colour; remove lime glow from everything |
| 5 / Well | olive-green twice | 5 bleached and chalky (lost paint); Well: dry red earth, then water blue |
| 6 | brown, then gold bloom | darkest wood to the brightest frame of the whole game |

Chapter 5 and the Stepped Well currently look like one level.

## Camera

The follow camera is already good (`world.gd`: sprung look-ahead, `COMING` lean toward gaps and foes, opening when she stands, closer at story moments). What is missing is **authored composition**. Add, through the existing `mood(x).zoom` zones:

| Moment | Shot |
|---|---|
| First sight of the Mahua (Ch1) | pull out until she is tiny, tree filling two thirds, hold 3 s |
| Ridge, first valley view | already done; use as the template |
| Well rim (Stepped Well) | frame the whole well and its three lamps at once: the puzzle becomes readable |
| Watcher rises (Ch5) | low, slow push so its head leaves the top of frame |
| The climb (Ch6) | tall framing, the grey rising at the bottom edge |
| Last bud | almost still; her and the petal, nothing else |

Keep: no cuts during control, Baghdev's scene untouched.

## Animation and life (needs your eyes; judged from stills and code)
- Present: gather before jump, dip on landing, turning skid, looking at what is near, emotional faces, scarf glide.
- Check by eye: turning mirrors her so the staff changes hands; hands float when climbing; deer has nine drawings; swimming rotates a side pose. All are listed in [KNOWN_ISSUES.md](../KNOWN_ISSUES.md). The staff swap and the deer are the ones a trailer will expose.
- Add reactions, not particles: grass that parts around her ankles, branches that dip when she lands, birds that leave a bough as she arrives, the scarf lagging in wind before the wind moves her.

## Scene-by-scene fixes

| Scene | Wrong | Change |
|---|---|---|
| Title | another girl, another style | repaint with the in-game girl beneath the wall-painted Mahua; use it for the Steam capsule |
| Ch1 end tree | small and thin | twice the height, bare branches against open sky, roots running through the ground line |
| Ch1 Fade, Ch2 root | near black | keep one lit silhouette and the ground lip |
| Stairs, Well walls | flat brick tile | hand-painted plaster with broken edges, water stains, painted borders at top only |
| Ch3 platforms | identical flat bars | lashed bamboo with sag; bends on landing |
| Ch6 slabs | plain rectangles | root shelves |
| Pattern animals | unlit stickers | let them live on surfaces (on trunks, walls, water) and leave them only when woken |
| Level joins | card and fade | show the next place at the right edge, as Ch3 into Ridge |
| HUD counter | checklist | show only for 3 s after a pick-up |

## Story scenes
Keep the art. Add movement inside the painting (a brush stroke appearing as the line is said), one slow push per shot, larger captions for phones, and cut the opening to about 70 s or let her walk during its last third.
