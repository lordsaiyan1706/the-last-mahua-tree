# The Lamp Road

**Changed in 0.25, after the lead got stuck at a lift on a phone.** A lift only counted the lamp in the middle of its back: pushed on to the cliff the lamp was lost to it, the lift sank after 1.4 seconds, and the lamp lay where nobody could get behind it. Now a lift counts the lamp anywhere on its back, never goes down with her on it, waits 4 seconds and sinks less than half as fast. A lamp that lies over the top of a vine rolls aside when she climbs.

First version, 29 Dec 2026: Chapter 1's pattern bridge, seed lamps and pushed stone, taken further ([LONGER_GAME.md](LONGER_GAME.md), ideas 1, 2, 3, 20). `game/scenes/lamps.tscn`, `game/src/lamps.gd`.

**Where:** between Chapters 1 and 2. The tree woke for one breath and slept again. Perhaps it is only the dark, she thinks, and rolls the old lamp along the road that once was lit every evening. At the end every lamp burns, and it was not the dark. Then Chapter 2 begins as it always did: she asks the tree what is wrong, and it has no answer.

**One rule:** roots rise where the lamp's light falls, and sink when it goes. Its lid can be shut and opened (E).

| Step | What she does |
|---|---|
| safe | rolls the lamp onto a root: it lifts the lamp, and her with it |
| costly | a bridge that is only there where the lamp is: she has to stay with it |
| turned round | thorns that close in the light: shut the lid and push on in the dark |
| costly | the lamp left lying in a pit holds the roots to a feather; the root out of the pit is closed by thorns at its top, so: shut the lid up there. The root holds as long as she stands on it |
| set piece | the lamp floats away down a stream, and she runs above it from root to root, in its light |
| mixed | thorns in the middle of a bridge of light: shut, hurry, open |
| end | the great bowl takes the fire, and it runs back along the whole road |

**Fairness:** the lamp comes back to her if it is lost. It rolls away from corners by itself. A trembling root is about to let go. Thorns never close on her or on the lamp. The five great posts stay lit and hold what is near them. Every feather makes the lamp shine 8 % further. Two painted slabs show the ideas; words of help after 20 seconds.

## For you to decide **[REVIEW]**
| | |
|---|---|
| A road of lamps lit every evening | invented, a kindness and not a rite. It can be changed if it looks like one |
| "Not everything that sleeps is waiting for the light" | mine, not a proverb |

## Testing
```bash
godot --headless --fixed-fps 60 --path game res://tests/lamps.tscn
```
`-- --from=bridge|thorns|pit|stream|last` starts at one part. `-- --from=clumsy` uses every lift as somebody does who does not know how it works; `-- --from=anywhere` puts the lamp in nearly a hundred places and rolls it on from each. The automated player needs 2 min 34 s with the end. **One person has played it, as far as we know not to the end.** How it joins the journey: `tests/joined.gd`. Somebody who presses anything at all: `tests/monkey.gd`.
