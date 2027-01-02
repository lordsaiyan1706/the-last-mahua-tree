# What to press, and what can be used (0.56)
A player's review: the hints were too faint, and one could not see what can be used.

## The words
`game/src/hint_line.gd` writes everything that names a button.
- **Small and plain (0.83):** 26 px of 1080, no ground behind, only a breath of dusk round the letters; each key in a thin golden ring. (Bold on a dark ground until 0.82: the lead found it intrusive.)
- **On the glass nothing is written over the forest.** The button itself is lit, and over it stands in small letters what it does: "wake the stone", "hold in the air" (`THUMBS` in page.gd). Only what has no button is said below.
- **Nothing jumps:** a word over a thing stays where it came, it is put down after the camera has moved (`process_priority`), and a new word comes only when the old one is gone.
- **They leave.** A word below stands for 3.8 seconds and goes, a word over a thing for 3.4 (once more after 13). The golden edge stays.
- A word below goes, even if she stays; 24 seconds later it comes once more.
- **They are not repeated.** Seen twice in a journey, a word waits until she has stood there for 7 seconds. With "Help: soon" in the settings it does not wait. Need of air and "hold" are not timed.
- **To touch:** the word says what her hand does there (`_doing()` of the level; Chapter 1 has its own, the stones that teach say "Wake the stone", everything else "Touch").
- Counted in the journey file under `told`. Code: `_speaks()` in page.gd.
- In the texts a key stands in square brackets: `"Hold [Space] in the air"` (`WORDS` in page.gd, `WISDOM` in chapter.gd). A text that names a key without them fails `tests/gold.gd`.
- **To touch:** the words stand over the thing itself, never over her face. Everything else stands below.
- **On the glass** the button that is named turns gold. All of the buttons are a little easier to see.

## The golden edge
`game/src/gold.gd`, `game/shaders/gold_edge.gdshader`. It follows the painted outline, with a slow light going along it, as on the menu's stroke.

| What | How |
|---|---|
| to touch: stones, lamps, wheels, screens, flowers, the deer | quiet from afar, clear in reach, gone once it is done |
| to push, to swing on, to bend: stones, vines, bamboos | the same, while she is near; gone while she holds it. A stone: "Hold [RT] and lean the stick to push or pull", on the glass "hold" over a button of its own, the stone with two arrows (0.88) |
| places without a picture of their own: the old wall, the water's end | a little gold on the ground |

**A checkpoint is turquoise (0.62), never gold.** The flower on the bent root was the same gold as the lamps, the flowers she gathers and the sun. Now no other light in the forest has its colour, asleep or awake. The first one of **Chapter 1** says "Checkpoint! If you fall, you come back to this flower", for 5 seconds; no other does, and no other chapter. Each one plays `checkpoint`: a deep stroke on a hollow trunk and one breath of a far flute, 1.3 seconds (0.64). In the pause menu: "Return to the last checkpoint". Colours: `SAFE_FLOWER` in chapter.gd, `crook()` in art/studio/chapter1.py. Sound: art/studio/checkpoint_sound.py.

**What it does not do**
- It says that a thing can be used *now*, never what it is for. A lotus that wakes to light, or a stone held by roots, has none.
- Nothing hidden has it (the wall of the secret place in Chapter 1, the shy deer).
- Nothing round Baghdev has it.
- Nothing is gold while a scene plays.

A level names what can be touched in `_things()`. Whatever `_touchable()` finds and `_things()` does not is an error in every test run (an `assert` in gold.gd), so a new thing cannot be forgotten.
- **Reaching for nothing (0.84):** everything near her that can be used shows its edge for a second and a half.
- **"Game saved" means what it says (0.92).** Whatever happens after it is gone when she falls: flowers, feathers, freed grey ones, who was fed, and what was moved or turned. It now stands in the corner at every save, also after a story moment or a solved step (`_save()`, `_give_back()` in chapter.gd; `tests/rollback.gd`).
- **"Game saved" (0.84):** three seconds in the corner at a checkpoint, never in the middle (`saved()` in page.gd).
