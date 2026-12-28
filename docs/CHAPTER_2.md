# Chapter 2: The River's Memory

In its middle lies [The Water Stairs](THE_WATER_STAIRS.md).

Third version, 27 Dec 2026: the stretch from the gorge to the grey lake rebuilt as the game's showpiece, after outside feedback. `game/scenes/chapter2.tscn`. Follows Chapter 1, or choose it under **Chapters** on the title screen.

![The river](../art/concepts/chapter2/river.webp)

## The journey

| x | Place | What she does |
|---|---|---|
| 0 to 3300 | Morning bank | learns to swim in a calm pool; a feather lies at the bottom |
| 3300 to 5600 | The gorge | follows a great old fish through the dark; its wake carries her |
| 6880 to 7900 | The well | brings a sleeping lotus into the sun, touches the Mahua's root, rides the flower up the shaft |
| 8760 to 10900 | The grey lake | a hard crossing: turtles that dive, flowers that throw her, a vine |
| 11360 | The river stone | frees it from the Choked Root, wakes it, and the whole river comes back |
| 11700 to 19400 | **The flood** | rides a log, jumps dead branches, changes logs twice as they break up |
| 19400 to 22700 | The falls | glides down from them into the lake; last feather in the deep |
| 23600 to 25200 | The still water | touches it, and it shows her the Mahua in bloom, upside down, for a few breaths |

50 flowers, 3 feathers, 7 lights.

![The rise](../art/concepts/chapter2/the_rise.webp)

## The showpiece, in five parts
1. **Under water.** The old fish goes ahead, waits for her and lights the way. Close behind it, she is pulled along. She can also get through without it, more slowly.
2. **Puzzle.** The first stone raises the water and a closed grey lotus with it. The stone on the ledge starts, stops and reverses the water; swimming pushes the bud too. About 2.6 seconds in the sunbeam open it.
3. **The Mahua.** The flower's light finds a root on the wall, drawn with the great tree's own ribbons. She touches it (E), its pattern wakes, and far away one flower opens on the bare tree. Nothing is explained. The line "Far away, the Mahua remembered one flower." is mine **[REVIEW]**.
4. **The rise.** She steps on the flower and the river lifts it up the shaft. Where she leans, it goes. Four dead roots stand in the way; each breaks after one hit, and falling in the water is no failure.
5. **The crossing.** Turtles tremble, then dive, 1.5 to 1.7 seconds after she lands.

If she falls during the rise, the well waits ready, with the flower open. Saves of this chapter from before this version start over.

## Wisdom: what the forest teaches her
She keeps what she learns. It is listed in the pause menu under **What the forest taught**.

| Wisdom | Where | What it gives | Keys |
|---|---|---|---|
| Wind | Chapter 1, the scarf stone | glide | hold Space |
| Root | 560, first stone of Chapter 2 | strike with the staff; three in a row strike hardest | J or left mouse, B |
| River | bursting out of the well | River's Way: rush straight through danger, on land or in water | K or right mouse, RB |
| Flower | 8440, the high bank | Bloom: a ring of light that reaches through bark | hold J, let go |

The one-line teachings were written for this game. They are not Gond proverbs **[REVIEW]**.

## What she meets
Dead roots and ash set moving by the Fade. **None of them is a real animal of the forest**, and each lets go butterflies and light when it comes apart.

| | Where | How it fights |
|---|---|---|
| Husk | banks | draws back, then lunges; open to blows while it rests |
| Barked husk | high bank, shore | blocks from the front: rush through it, or bloom |
| Ash moth | in the air | rises, then dives |
| Grey pike | under water | backs off, then charges |
| **The Choked Root** | grown over the river's stone, 11560 | spears from the ground where it glows, falling thorns, ash moths. Its heart opens after each attack |

She has four petals of strength. Flowers mend a third of one; lights mend all. What she has freed stays freed.

## New rules
- **Air:** about 17 seconds with her head under, shown as bubbles. Running out returns her to the last light. Left alone, she drifts up.
- **Kick:** Space under water. At the surface, Space leaps out.
- **The flood** never punishes a fall into the water at once: she has about 5 seconds to climb back on a log. Meeting a branch while standing does.

## Left out on purpose
| | Why |
|---|---|
| The River Spirit from your concept sheet | in or out is still **[REVIEW]** |
| Why the river is ill | **[REVIEW]**: only that it shares the tree's fading |
| Baghdev | his rules are yours to write |

The rings and waves on the river stones, and the patterns on fish and turtles, are decoration and carry no stated cultural or religious meaning.

## Changing and testing it
The riverbed is `C.LAND` and `C.ROCKS` in `art/studio/chapter2.py`; run that and then `scene_chapter2.py` (which discards changes made by hand in Godot).
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter2.tscn
```
Add `-- --section` for the showpiece alone, or `-- --odd=nofish|noroot|still|fall|die|between` for the ways it can go wrong.
