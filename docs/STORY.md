# The story

> **On hold, 28 Dec 2026.** The lead did not like this version (it repeats the petal, and the unfinished wall contradicts the opening). The cinematics stay as they are for now. A new story, about a missing brother, is being talked about.

One story runs through every chapter. It is written for this game: **not a Gond story**, and nothing in it is presented as one **[REVIEW]**.

## In one breath
An old woman paints the finest wall in the village. Every spring she tells the great Mahua's story, and every spring she stops before the end.
She dies with the wall unfinished, and **a story that no one tells turns grey**. That is the Fade.
Her granddaughter sets out, she says, to ask the tree how it ends. But she already knows. Her grandmother whispered it to her on the last night.
She cannot say it, because when the story ends, her grandmother is really gone.

## What each chapter gives
| Chapter | Its cinematic tells | The forest teaches | So the player learns |
|---|---|---|---|
| 1 The Fading Bloom | the wall, the tree, the morning it stopped, one girl who walked the other way | *What is held too tightly cannot fly* | something is wrong, and it began with her |
| 2 The River's Memory | the old woman was her grandmother; an untold story turns grey; the tree gave no answer | *Water does not fight the stone. It goes on* | what the grey is |
| 3 The Bamboo Realm | the teller was a boy who left that night, and looked back; what lies unfinished gets eaten | *Bend, and you will rise* | who is speaking, and what the Pale Moth is |
| 4 The Spirit Woods | all of them had told her: let go. She already knew the ending | *A light held close shows only your own feet* | why she really walks |
| 5 (to come) | | | the ending is said |

## Things to watch for
- **The drawing.** On the empty side of the wall is a chalk figure the old woman never painted. Chapter 2 passes it almost unseen. Chapter 4 lights it up: a girl with a staff and a basket, giving a petal back to the tree. The ending was always her.
- **The petal** goes ahead of her into every chapter. Where it passes, the forest has its colours for a moment.
- **The tune** is the title song, and in every cinematic it stops before its last note.
- **The teller** is that boy, grown old. A person: not an ancestor, not a deity, and never Baghdev.

## The ending, planned for Chapter 5
She paints the figure on the wall and says the last line aloud, the one her grandmother always stopped before: *"And now you tell it."*
The families come back, the tune reaches its last note, and the old man's voice says how he knows all this: she told him.

## Rules
- Baghdev is in none of the cinematics and is not explained by them. His one approved scene stays wordless and silent.
- The death is shown by an empty place, a brush in its bowl and a lamp going out. No rite is shown.
- The village is not to blame. The families left because there was nothing to eat.
- Music in the cinematics. When play begins it goes, and the forest does the talking, except while a being of light is near ([LIVING_FOREST.md](LIVING_FOREST.md)).

## How it is made
| | |
|---|---|
| Shared machinery | `game/src/cinema.gd` |
| Chapter 1's scene | `game/src/opening.gd`, 104 s ([OPENING_AND_MENUS.md](OPENING_AND_MENUS.md)) |
| Chapters 2, 3, 4 | `game/src/story.gd`: 62, 68 and 73 s |
| Paintings and people | `art/studio/story.py` |
| Music | `art/studio/story_music.py` |
| Voice | `art/studio/voice.py`, from `art/voice/`. A line without a recording is shown as words only |

Each plays when a chapter begins for the first time, or is chosen under **Chapters**. Space, E or Esc skips. Watch one directly:
```bash
godot --path game res://scenes/chapter4.tscn -- --opening
```

## Voice: what is recorded
| Lines | State |
|---|---|
| Opening, first ten | recorded |
| Opening, `voice_10`, `voice_11` | **not yet** |
| Chapter 2, `voice_2_0` to `voice_2_6` | **not yet** |
| Chapter 3, `voice_3_0` to `voice_3_6` | recorded |
| Chapter 4, `voice_4_0` to `voice_4_7` | **not yet** |
