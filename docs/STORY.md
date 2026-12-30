# The story

Decided by the lead, 28 Dec 2026: the guiding leaf is her grandmother. **It is never said.** *"People remember what they work out themselves."*

One story runs through every chapter. It is written for this game: **not a Gond story**, and nothing in it is presented as one **[REVIEW]**.

## In one breath
An old woman paints every wall in the village and leaves one corner empty. The morning she is gone, the great Mahua stops. A petal finds her granddaughter and leads her through the forest. At the end the last bud needs that petal, and the girl has to let it go. The tree blooms. She paints the corner: herself, giving the petal back.

## The secret, and how it is told
No line, title, hint or menu says who the petal is. There are only habits:

| Habit | The old woman | The petal |
|---|---|---|
| **The knock**: two quick, one after a breath | her brush on the rim of the bowl, in the opening | whenever it calls the girl on, in the scenes and in play |
| **The tune** | hums it while she paints | someone hums it in the dark (Chapter 4), and at the last bud |

| Chapter | Its scene | What can be noticed |
|---|---|---|
| 1 | the old woman, her empty corner, the morning it stopped | on that morning a petal lies on the rim of her bowl. The teller says *"The tree's last petal went looking for her."* He is wrong, and does not know it |
| Lamp Road | she lit a road of lamps every evening, so that no one had to come home in the dark; one by one they went out | *"And no one went to look."* The girl lights them all: *"But it was not the dark."* |
| 2 | the river still holds her from when she was young | the petal stays by the reflection when the picture wants to go on |
| 3 | the teller was a boy that night, and looked back | *"And she was talking to someone."* |
| Ridge of Winds | long before she was old she danced up there, in a red cloth | the wind knows the girl's red scarf *"at once"*. At the end it lifts the petal away, and she reaches out and closes her hand on it, while he says *"You can only open your hands."* |
| 4 | all of them had told her: let go. Then humming in the dark, and chalk lines in the empty corner | *"She knew the tune."* |
| 5 | the light is smaller; she holds it tighter | it knocks twice. The third does not come |
| 5, in play | remembering near the last wall (x 23290), a woman is painting there. She knocks her brush, stops, and turns round to the girl | only who remembers just there meets her. Nothing points to it |
| 5, the last wall | four paintings return when she touches the wall; a fifth paints itself, steps going down to water. Nobody holds the brush | the petal waits beside it, and knocks twice when she lays her hand there. The third does not come |
| Stepped Well | the dry year: everyone leaves, and a young woman in red still carries one jar a day, half of it into the forest | *"We asked her who it was for. She only laughed."* She stops before something very large, and one flower opens |
| Stepped Well, its end | the still water shows the great tree bare, with one bud. The petal comes down over it and pales | what the bud will need |
| 6 | the same bud, painted on the wall at home. The old woman tells the children the story, reaches it, and lays the brush down | *"Every spring she stopped before the end."* *"Now she knew why."* *"Because when a story ends, the one who told it is gone."* The bud brightens as the petal pales |
| 6, the last bud | the petal goes to the bud, comes back once, and she lets it go. **The player does it:** by letting go of the button (0.35) | the only thing in the game that is done by not doing something |
| After | the families are home; the corner is painted; the teller is old; *"And now you tell it."* | the girl knocks her brush on the bowl: two quick, one after a breath |

**The petal in play** (`game/src/guide.gd`): if she has got nowhere for 48 seconds (20 with Words of help), it appears, goes a little way towards the next light, waits, knocks, and fades. Never in Baghdev's scene, in water, or near danger.

## Rules
- **Never explain it.** If a new line makes it plainer, leave the line out.
- It is one girl and one grandmother, not a claim about what anyone believes happens after death. No rite is shown; the death is an empty place, a brush in its bowl, a lamp going out. It would be good to ask an elder whether it feels right **[REVIEW]**.
- Baghdev is in none of the scenes and is not explained by them. His one approved scene stays wordless and silent.
- The teller is that boy, grown old: a person, not an ancestor, not a deity, never Baghdev.
- The petal flies the length of a chapter once, in the opening, and never again.
- The village is not to blame. The families left because there was nothing to eat.

## How it is made
| | |
|---|---|
| Shared set, the petal, the knock | `game/src/wall_set.gd`, on `cinema.gd` |
| Opening | `game/src/opening.gd`, 113 s |
| Chapters 2 to 6 and the last scene | `game/src/story.gd`: 45, 65, 53, 21, 27 and 46 s |
| Paintings and people | `art/studio/story.py` |
| Music, the humming | `art/studio/songs.py`, from `art/music/`. Where she hums there is no other music |
| Voice | `art/studio/voice.py`, from `art/voice/`, unaltered |

Each plays when a chapter begins for the first time, or is chosen under **Chapters**. Space, E or Esc skips. Watch one directly, or the last with `--ending` in `chapter6`:
```bash
godot --path game res://scenes/chapter4.tscn -- --opening
```
Test: `godot --headless --fixed-fps 60 --path game -s res://tests/story.gd`

## 0.34: one run from the last wall to the heart
The lead, playing: the well came with no scene and no payoff, and Chapter 6 opened on a line nobody could place. The scenes above for 5, the well and 6 were made to follow from each other: the wall shows the well, the well shows the bud, the bud is the one she never painted open. New words, written by the assistant and approved by the lead: *"There was a year the rain forgot us."*, *"Every evening she climbed down, and came back with one jar."*, *"Half of it she drank. The other half, she carried into the forest."*, *"We asked her who it was for. She only laughed."*, *"Now she knew why."* They are nobody's traditional story **[REVIEW]**.
Pictures: `art/studio/story_well.py`. Voice: `art/voice/well.mp3`, unaltered. Music: `story_w`, cut from the lead's songs.

## Not used any more
Recorded, but no longer in a scene: `voice_6_0`, `voice_2_0` to `voice_2_4`, `voice_4_3` to `voice_4_6`.

## Opening scenes of the two new levels, 0.23
Both now play on the grandmother's wall, like those of the chapters (`game/src/story.gd`, pictures by `art/studio/story_more.py`). **The Lamp Road:** she lights the lamp at the last house, and one after the other they burn all the way to the tree; then they go out again, the furthest first, and she with the last. **The Ridge of Winds:** the petal goes up over the painted bamboo and the high land paints itself under it; a young woman dances before it in the light of one lamp, her shadow on the hills, until the wind takes her red cloth; then that wind comes over the real ridge, down to a girl with a red scarf.
