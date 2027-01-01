# Chapter 1: The Fading Bloom

Playable from start to finish: `game/scenes/chapter1.tscn`, which a new journey starts with, after the opening.

![The bare Mahua](../art/concepts/chapter1/bare_mahua.webp)

**Second version, 27 Dec 2026.** Your verdict on the first was "very boring". Nothing pushed back, there was one kind of jump, and it was silent.
Added: a scarf that glides, mushrooms and warm air, the Fade chase, and sound.

## The journey

| x | Place | What she does |
|---|---|---|
| 0 to 2480 | Golden woodland | crosses the log, startles a deer, **wakes her scarf** at a small standing stone |
| 2480 to 4900 | Steps and gully | **first glide**, over warm air; a mushroom rescues a fall, another throws her up the wall |
| 4900 to 7200 | The high boughs and **the breathing hollow** (0.37) | leaps, a hidden feather, and roots across the way: see below |
| 7200 to 8620 | The fading grove | wakes the patterned stone; the bridge grows, and something far behind answers |
| 9240 to 22568 | **The chase**, in three parts (0.39) | the Fade comes: see below |
| 22568 to 25158 | The old vault | quiet again: two lamps, a stone, a gate |
| 25158 to 26488 | The great chasm | the longest leaps, with warm air at the end |
| 26488 to 29668 | The bare Mahua | colour returns for a breath, one petal falls |

64 Mahua flowers, 4 feathers, 7 lights that remember her place. Music plays only while a being of light is near.

## The hidden place (0.40)
Left of where the game begins. The picture ends at a curtain of leaves; they are only leaves. After a picture and a document of the lead's, 30 Dec 2026.

| Step | |
|---|---|
| Found by | walking left at the start; or the deer that comes when her scarf has woken and goes back through the leaves. Walk and it waits for her; run at it and it is gone, but by the same way |
| Asked | a bank too high to leap. Without her scarf she can only look up at the roof behind it |
| Puzzle | a stone lies on a mouth of the ground. Pushed off, the ground breathes and lifts her. The hollow later asks for the opposite |
| Found | a painted house the forest has taken back. Touched, its wall painting gets its colours again, out from her hand, and stays awake |
| The card | one true thing at one side. She is never held; it goes when she walks on. Larger on a phone |
| Also | a fourth feather behind the jars, eight flowers, a stag and a fawn |

**Changed in 0.42, after the lead played it**

- **Nobody gets in alone.** The leaves are shut (`LeafWall`). They give a little, rustle, and stay shut. They open for the deer once it trusts her, and then stay open (`led` in the save; older saves that had been inside are open).
- **A frightened deer is gone.** It gallops at 980 px/s, she runs at 430, and the leaves shut behind it. When she has been calm for seven seconds and stands at least 640 px from the edge of the picture, it looks out again. Nothing is lost for good. Its tail goes up and a hint says "go softly" before it bolts.
- **The hollow is 1180 px wide** from the breath to the far bank (it was 190) and 380 px deep there; her jump is 250. The breath reaches higher (y 700). Tested: jumping from the stone, and at the foot of the bank, does not get her over. The deer clears it in one bound, and shows the way.
- **The deer has joints** (`art/studio/deer.py`): 12 pictures of gallop, 8 of trot, a tail that goes up. Light deer gallop with two moments in the air, one stretched and one gathered (A. I. Dagg, *Gaits and Their Development in the Infraorder Pecora*, University of Waterloo); a fleeing chital shows the white of its tail. The picture follows the land, not the clock, so hooves do not slide. The same deer is in the opening, on the first path, and carries her in Chapter 3.
- Found on the way: what a chapter added to `place.look` and `place.zoom` was overwritten before the camera read it. Now `place.lean` and `place.tight`. So the view makes room for the card at the wall, and looks up in the breathing hollow, as was meant.

**How it sounds (0.41, asked for by the lead)**

| Moment | What is heard |
|---|---|
| The deer moves | small hooves in dry leaves, one by one, its flank against the bushes; all from where it is |
| It waits | now and then one soft call; sooner when she stays behind, never when it is afraid |
| She is near it | a warm low tone and single flute notes, far apart. The nearer, the clearer |
| She moves too fast | the music sinks first, before the deer goes: a quiet warning |
| It takes fright | the music is gone. It does not come back for that deer |
| Behind the leaves | a rustle, one breath of nothing, then another air: bees and warm stillness, one whistling thrush behind the house, and the air blowing over the old jars by the door |
| The wall has woken | bird and jars come a little nearer |

"Music: off" silences the music near the deer; the jars and the bird belong to the forest. Made by `art/studio/sfx_deer.py`. Chosen by measuring, not by ear.

**The fact:** "Animals, plants and trees are painted on the walls of Gond homes. These wall pictures are called bhittichitra."
Source: [Asia News Network, 9 Jan 2025](https://asianews.network/mud-walls-to-international-galleries-the-evolution-of-gond-art/), read on 30 Dec 2026: "Bhittichitra is painted on the walls of houses, and these paintings include images of animals, plants and trees."
**[REVIEW]** A Gond person should read the card and see the painting before the game is sold. The painting is ours, inspired by Gond art: plain dots, dashes and triangles, no painter's own marks.

**Not decided, so not said:** who lived there and who painted it. The document's idea that it was her grandmother is a story decision for the lead.

Made by `art/studio/old_house.py` (house, painting, card), `art/studio/chapter1_west.py` (the ground; run it after `chapter1.py`) and the end of `scene_chapter1.py`. `-- --hidden` plays it.

## The breathing hollow (0.37)
The pit under the boughs has one breath and three mouths. The breath leaves by the first one that is open.

| Step | What she works out |
|---|---|
| Asked | living roots close the way to the grove. Below her the hollow breathes |
| Safe | the first mouth breathes and lifts her out again. The others only shiver |
| Harder | a boulder fits a mouth. The breath moves to the next one, and lifts her to the boughs |
| Turned round | the boulder up there has to fall into the very breath that carried her |
| Joined | the last breath goes through the roots, and they give way. It lifts her too, if she is down there |

- Any order works, and one mouth always breathes: she can never be shut in. `-- --other` plays it the other way round.
- **No wrong push (0.61, asked for by the lead).** Both boulders used to go only to the left, and nothing told her why. Now each goes either way, and **any two** closed mouths open the roots. A mouth lies under each end of the bough, so the high boulder always falls into one; if that one is full, it lands beside it, on the side of the next. After the first closed mouth the roots give a little and the picture goes to see it: there is more to come.
- `-- --ways=low,-1,1` plays any of the eight ways: which boulder first, and where the low and the high one are pushed (-1 left, 1 right).
- The two rescue mushrooms down there are gone; the breath does their work.
- 0.37 had a cliff here with a view of the bare Mahua, and the forest melted away for it. The lead found the change of picture random: both are gone since 0.38. The Mahua is first seen at the end of the chapter, as before.

## The chase (0.39)
It was 14 seconds. A clean run is 29 now; the way is twice as long, and each part asks for something else.

| Part | What she does |
|---|---|
| Run, 9600 to 14000 | as before: leaps, a slope, two boughs that break, a mushroom up the wall |
| Up into the trees, 14000 to 18400 | the breath she knows from the hollow lifts her; pale boughs break, green ones hold; great trees fall behind her; the grey floods the ground below |
| The great glide, 18400 to 22118 | one flight over four breaths of warm air, and the light at its end |

- **Half way there is one long bough that still has its colour.** Who has stood on it wakes there again.
- Nothing changes the picture: it is one forest from the first step to the last.
- Up there the Fade comes on a little more slowly, because she climbs more than she runs (`_through_the_trees` in `chapter1.gd`).
- The treetops were put in at x 14000 (`PUT` in `art/studio/chapter1.py`). All behind them moved along with their paintings unchanged.
- `-- --chaseonly` plays only the chase, `--slow` hesitates in it.

## The Fade
- A front of grey smoke that drains colour and light. Trees and boughs die as it arrives.
- It hurries when far behind and hesitates when close, settling about 410 px behind a clean run. Standing still is always fatal.
- Being caught costs only the chase: she wakes at the light just before it.
- A light holds it back. **What it is and where it comes from is not said** **[REVIEW]**.

Its feel is set by `FAR` and `NEAR` at the top of `game/src/fade.gd`. The glide is set on the Traveller (`glide_fall`, `glide_speed`, `warm_air`).

## Sound
Everything is synthesised by `art/studio/sound.py`: no recordings, and no traditional or sacred music is used or imitated.
Beds follow the place (forest, pale wind, vault, the chase) and how much of it has come back to life; footsteps, scarf, mushrooms, animals,
flowers and lights have their own sounds. The pause menu sets sound to on, quiet or off.
```bash
python3 art/studio/sound.py
```

## Rules this chapter keeps
- Almost no words: a title, short key hints where first needed, an ending line. The tree's cause is **not** explained.
- No enemies to fight. A fall returns her to the last light in under a second.
- Every new move is shown somewhere safe before it matters.
- The motif on the stone (dots and leaves) is decoration and carries no stated cultural or religious meaning.

## Left out on purpose, waiting for you
| | Why |
|---|---|
| Baghdev | his rules are yours to write |
| The settlement and its people | how homes should look is **[REVIEW]** |
| Why the Mahua fades | **[REVIEW]**; the ending leaves every option open |

## Changing it
Open `chapter1.tscn` in Godot. Flowers, feathers, lights, vines, mushrooms, warm air, animals and hints can be dragged or duplicated and the game follows.
The ground cannot: its shape is painted. Change `LAND` in `art/studio/chapter1.py`, then:
```bash
python3 art/studio/chapter1.py
```
```bash
python3 art/studio/scene_chapter1.py
```
The second command rewrites the scene and **discards changes made by hand in Godot.**

## How it is tested
`game/tests/chapter1.tscn` plays the whole chapter with the player's own keys: a fall, the hidden places, both puzzles, being caught,
and outrunning the Fade both cleanly and after hesitating. It stops at the first thing that fails. `saving.gd` checks saving, continuing and beginning again.
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter1.tscn
```
```bash
godot --headless --path game -s res://tests/saving.gd
```
`-- --hollow` plays only the breathing hollow. The test plays about three and a half minutes of game time, close to the shortest route. A person will take longer; how long is unmeasured.

## Its trees and landmarks (0.79)
| Stretch | Trees | What is only there |
|---|---|---|
| home wood, to x 3000 | sal, square-barked giants, pale ones | the Mahua far off (x 1000); the hollow giant (x 2560) behind the scarf's stone |
| high boughs, to 7600 | banyans, giants, old forked ones | the great banyan (6330) |
| grove and chase | leaning, dead and pale ones | the broken tree in the chasm |
| roots and vault | banyans, old forked ones | |
| to the Mahua | pale ones, few | the leaning pair under its own roof; a hollow, a hill, the Mahua |

To change the mixture: `GROWS`, `LANDMARKS`, `AFAR` and `MS` (its size) in `art/studio/scene_chapter1.py`.

## The first wall (0.83)
Players walked past the stone that wakes the scarf and were stuck later. The second step after it (x 2916) is now 456 px high, and a leap is 250: nobody gets by without the scarf. Before it a wind rises (x 2790) with two flowers in it. Who stands there without the scarf for two seconds is told that the stone behind is still asleep, and it begins to glow. From the top one can glide over the gully. The deer of the steps goes into the hollow tree instead of up the wall.
