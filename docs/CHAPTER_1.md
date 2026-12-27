# Chapter 1: The Fading Bloom

First complete version, 27 Dec 2026. Playable from start to finish: `game/scenes/chapter1.tscn`, now the scene that opens when you press Play.

![The bare Mahua](../art/concepts/chapter1/bare_mahua.webp)

## The journey

| x | Place | What she does | What it tells |
|---|---|---|---|
| 0 to 2480 | Golden woodland | walk, run, cross a fallen log; a deer grazes and bolts | the forest as it should be |
| 2480 to 4900 | Stone steps and valley | jumps of rising height | |
| 4900 to 7200 | The high boughs | climb a vine, leap between boughs; a feather is hidden above | falling here costs only height: a vine leads back up |
| 7200 to 8620 | The fading grove | a second deer clears a chasm she cannot | colour drains from ground, leaves and light |
| 8330 | The patterned stone | touch it: the pattern wakes and a root bridge grows | patterns and life are connected |
| 9240 to 11990 | The old vault | wake two seed lamps (one up a vine, one beyond a stone she must push) to open the root gate | care brings light back |
| 11990 to 13320 | The great chasm | the longest leaps, third feather | |
| 13320 to 16500 | The bare Mahua | she touches it: colour runs through the wood, one petal falls, and it fades again | the question the game sets out to answer |

22 Mahua flowers, 3 feathers, 6 lights that remember her place.

## Rules this chapter keeps
- Almost no words: a title, short key hints where first needed, an ending line. The tree's cause is **not** explained.
- No enemies. A fall returns her to the last light in under a second.
- Every new move is shown somewhere safe before it matters.
- The motif on the stone (dots and leaves) is decoration and carries no stated cultural or religious meaning.

## Left out on purpose, waiting for you
| | Why |
|---|---|
| Baghdev | his rules are yours to write |
| The settlement and its people | how homes should look is **[REVIEW]** |
| Why the Mahua fades | **[REVIEW]**; the ending leaves every option open |

## Changing it
Open `chapter1.tscn` in Godot. Flowers, feathers, lights, vines, animals and hints can be dragged or duplicated and the game follows.
The ground cannot: its shape is painted. Change `LAND` in `art/studio/chapter1.py`, then:
```bash
python3 art/studio/chapter1.py
```
```bash
python3 art/studio/scene_chapter1.py
```
The second command rewrites the scene and **discards changes made by hand in Godot.**

## How it is tested
`game/tests/chapter1.tscn` plays the whole chapter with the player's own keys, including a fall, the hidden places and both
puzzles, and stops at the first thing that fails. `saving.gd` checks saving, continuing and beginning again.
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter1.tscn
```
```bash
godot --headless --path game -s res://tests/saving.gd
```
The test takes about two minutes of game time by the shortest route. A person will take longer; how long is unmeasured.
