# Chapter 4: The Spirit Woods

In its middle lies [The Night Garden](THE_NIGHT_GARDEN.md).

First version, 27 Dec 2026. `game/scenes/chapter4.tscn`. Follows Chapter 3, or choose it under **Chapters**.

![Across the sky](../art/concepts/chapter4/across_the_sky.webp)

**One idea:** at night, a thing is only there while light touches it. In the dark, a few dots remember where a bough was.

| x | Place | What she does |
|---|---|---|
| 0 to 2560 | Dusk | fireflies gather to her at a glowing fern and stay about 13 seconds; the boughs over the gap are solid only near her |
| 2560 to 6380 | The night boughs | islet to islet before her light runs out |
| 6420 to 9620 | The wind | it takes her fireflies. Three shafts of moonlight walk to and fro: go when the light arrives, not when it leaves |
| 9760 to 13000 | The hollow | three **moonflowers** pass the moonlight on. Turn them (E). The first beam makes a stair, the last wakes the bud that opens the gate |
| 10060 | The stone | **the Night's Wisdom:** she can send her light ahead (B, or Y on a gamepad; W and S aim it) |
| 13380 to 14760 | The gap | her own glow is not enough here. She sends it, and it wakes a bud across the dark |
| 15120 to 21200 | **Across the sky** | steps of light rise before her feet and go out behind. The deer of light runs ahead, great animals of light cross the stars; up there is only wind |
| 22950 | The quiet | she lets her light go, and the woods keep it. Every sound stops |
| 23000 to 27600 | **Baghdev** | he is there. Be still, and he turns and walks; follow at a walk, at a distance |
| 27640 | First light | past the last trees he is gone, and the birds begin |

37 flowers, 3 feathers, 8 lights. **Shades**, loose pieces of the dark without a face, drift toward her when her light is low; light drives them off, and a blow sends them away for a while. Her bloom (hold J) also lights the boughs for a moment. The scarf hardly holds her, as the air is still.

## Baghdev
His scene and its rules: [BAGHDEV.md, section 11](characters/BAGHDEV.md). Approved by you as described; some questions are still open there **[REVIEW]**.

![He looks](../art/concepts/chapter4/baghdev.webp)

## For you to decide **[REVIEW]**
| | |
|---|---|
| The name "The Spirit Woods" | it is from your plan. Nothing in the chapter is called a spirit |
| "A light held close shows only your own feet." | mine, not a Gond proverb |
| The animals of light | outlines of this game's own drawings; decoration, no stated meaning |

## Changing and testing it
Ground: `C.LAND` in `art/studio/chapter4.py`; places: `scene_chapter4.py`; steps of light, moonflowers, moonlight: the constants at the top of `game/src/chapter4.gd`.
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter4.tscn
```
Add `-- --sky` for the run alone, or `-- --odd=dark|nostone|load|stand|rush` for the ways it can go wrong. The automated player needs 2 minutes; a person will take longer.
