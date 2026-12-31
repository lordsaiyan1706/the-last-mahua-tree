# What to press, and what can be used (0.56)
A player's review: the hints were too faint, and one could not see what can be used.

## The words
`game/src/hint_line.gd` writes everything that names a button.
- Bold, 32 px of 1080 (40 on a telephone), on a faint dark ground, low in the picture. (46 and 58 until 0.66: the lead found them in the way.)
- **They leave.** A word below stands for 4.5 seconds and goes, even if she stays; 24 seconds later it comes once more.
- **They are not repeated.** Seen twice in a journey, a word waits until she has stood there for 7 seconds. With "Help: soon" in the settings it does not wait. Need of air and "hold" are not timed.
- **To touch:** after three things touched only the key is shown.
- Counted in the journey file under `told`. Code: `_speaks()` in page.gd.
- Each key is a golden cap. It goes down now and then, as a finger would press it; where a button is to be held it stays down longer.
- In the texts a key stands in square brackets: `"Hold [Space] in the air"` (`WORDS` in page.gd, `WISDOM` in chapter.gd). A text that names a key without them fails `tests/gold.gd`.
- **To touch:** the words stand over the thing itself, never over her face. Everything else stands below.
- **On the glass** the button that is named turns gold. All of the buttons are a little easier to see.

## The golden edge
`game/src/gold.gd`, `game/shaders/gold_edge.gdshader`. It follows the painted outline, with a slow light going along it, as on the menu's stroke.

| What | How |
|---|---|
| to touch: stones, lamps, wheels, screens, flowers, the deer | quiet from afar, clear in reach, gone once it is done |
| to push, to swing on, to bend: stones, vines, bamboos | the same, while she is near; gone while she holds it |
| places without a picture of their own: the old wall, the water's end | a little gold on the ground |

**A checkpoint is turquoise (0.62), never gold.** The flower on the bent root was the same gold as the lamps, the flowers she gathers and the sun. Now no other light in the forest has its colour, asleep or awake. The first one of **Chapter 1** says "Checkpoint! If you fall, you come back to this flower", for 5 seconds; no other does, and no other chapter. Each one plays `checkpoint`: a deep stroke on a hollow trunk and one breath of a far flute, 1.3 seconds (0.64). In the pause menu: "Return to the last checkpoint". Colours: `SAFE_FLOWER` in chapter.gd, `crook()` in art/studio/chapter1.py. Sound: art/studio/checkpoint_sound.py.

**What it does not do**
- It says that a thing can be used *now*, never what it is for. A lotus that wakes to light, or a stone held by roots, has none.
- Nothing hidden has it (the wall of the secret place in Chapter 1, the shy deer).
- Nothing round Baghdev has it.
- Nothing is gold while a scene plays.

A level names what can be touched in `_things()`. Whatever `_touchable()` finds and `_things()` does not is an error in every test run (an `assert` in gold.gd), so a new thing cannot be forgotten.
