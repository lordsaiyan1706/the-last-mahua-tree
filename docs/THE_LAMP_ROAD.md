# The Lamp Road

**Changed in 0.25, after the lead got stuck at a lift on a phone.** A lift only counted the lamp in the middle of its back: pushed on to the cliff the lamp was lost to it, the lift sank after 1.4 seconds, and the lamp lay where nobody could get behind it. Now a lift counts the lamp anywhere on its back, never goes down with her on it, waits 4 seconds and sinks less than half as fast. A lamp that lies over the top of a vine rolls aside when she climbs.

First version, 29 Dec 2026: Chapter 1's pattern bridge, seed lamps and pushed stone, taken further ([LONGER_GAME.md](LONGER_GAME.md), ideas 1, 2, 3, 20). `game/scenes/lamps.tscn`, `game/src/lamps.gd`.

**Where:** between Chapters 1 and 2. The tree woke for one breath and slept again. Perhaps it is only the dark, she thinks, and rolls the old lamp along the road that once was lit every evening. At the end every lamp burns, and it was not the dark. Then Chapter 2 begins as it always did: she asks the tree what is wrong, and it has no answer.

**One rule:** roots rise where the lamp's light falls, and sink when it goes. Its lid can be shut and opened (E).

| Step | What she does |
|---|---|
| safe | rolls the lamp onto a root: it lifts the lamp, and her with it |
| costly | the gorge (0.93, below) |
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
`-- --from=bridge|thorns|gorge|stream|last` starts at one part. `-- --from=clumsy` uses every lift as somebody does who does not know how it works; `-- --from=anywhere` puts the lamp in nearly a hundred places and rolls it on from each. The automated player needs 2 min 34 s with the end. **One person has played it, as far as we know not to the end.** How it joins the journey: `tests/joined.gd`. Somebody who presses anything at all: `tests/monkey.gd`.

## The gorge (0.93)
The pit in the middle of the road is now 2,100 deep. Each step asks for a new thought:

1. Roots reach out over the gap in the lamp's light, as they did before. This time they give way: the lamp falls, knock by knock, and its lid shuts far below.
2. She goes after it in the dark, from stone to stone under her scarf. An old light waits at the bottom.
3. The lamp burns again and shows what has been standing beside her: the head of a great root. While the lamp lies on the floor it holds the way to a feather.
4. A smaller root lifts them beside that head. To get the lamp onto it she has to go round the lamp and push it back the other way.
5. The great root wakes when both are on it, and carries them up. It waits if she steps off, and comes down for her if she falls. Roots unfold from the walls as the light goes by.
6. At 760 thorns close over them, because of the light. Lid shut, they let her through. Who shuts it in time is not stopped at all.
7. It lifts her over the wood. Behind her the road takes the fire, lamp by lamp, back to the beginning; before her it is dark. Then it bends down to the road and stays there as a bridge.

Nothing in the gorge can lose the lamp: what falls on a stone rolls off it, and from above it comes back. `-- --from=gorge` plays it, `-- --from=odd` does everything wrong there. Art: `lamp_road.py` (`giant`, `crown`, `shaft`), walls and stones shared with The Hidden Sky. Sound: `sounds_093.py`. A save from before 0.93 goes on where it was.
