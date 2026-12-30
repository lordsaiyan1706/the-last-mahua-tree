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

56 Mahua flowers, 3 feathers, 7 lights that remember her place. Music plays only while a being of light is near.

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
