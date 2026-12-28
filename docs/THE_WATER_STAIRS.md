# The Water Stairs

First version, 28 Dec 2026: Chapter 2's water, taken further ([LONGER_GAME.md](LONGER_GAME.md), ideas 5, 6, 7). `game/scenes/stairs.tscn`, `game/src/stairs.gd`.

**Where:** in the middle of Chapter 2, at its fifth light on the high bank, after the well and before the grey lake. She hears water above her and goes to look. The level gives her back to that same light, once.

**One rule:** there is only one water. A wheel calls it into its pool, and it leaves the pool it was in. The same wheel again sends it back.

| Pool | What she does | Step |
|---|---|---|
| 1 | calls the water; a leaf floats up; from it she can leap higher than from the water | safe |
| 2 | brings the water along and swims | safe |
| 3 | slides a stone onto the leaf and ferries it over to hold a gate open | harder |
| 4 | needs the pool **empty** first, to push the stone onto the leaf on its floor; then the water lifts both | turned round |
| 5 | a stone on a leaf is high enough to reach the bank | mixed |
| 6 | swims a sleeping lotus into the sun, then to the wall; open, it throws her up | mixed |
| End | she lets the water go, and every pool on the whole way is full | |

**Moving a leaf** (changed 28 Dec after the first person played it and did not know how to go on at pool 3): she stands on the leaf and goes on pushing the stone, and both glide to the far bank; there the stone slides off. Without a stone the leaf goes where she stands on it. Swimming against it works too.

**Fairness:** near the surface what floats goes along with her, deeper she passes beneath it. A vine on the left of every pool leads out. A stone that sinks comes back to its bank. Every feather here gives her more breath and speed in the water. Three painted slabs show the ideas. Words of help after 20 seconds, and they now say what to do.

**The way in** is a ring of roots with a blue painted picture of water, not an ordinary light (`art/studio/ways.py`). The Night Garden has a violet one with a flower.

## For you to decide **[REVIEW]**
| | |
|---|---|
| The place, its wheels and pools | invented; no meaning is meant |
| "There is only one water" and "Let go, it is everywhere" | mine, not proverbs |
| The river after it is still grey | the water here is free, but the Choked Root still holds the river until its stone wakes |

## Testing
```bash
godot --headless --fixed-fps 60 --path game res://tests/stairs.tscn
```
`-- --from=ferry|empty|taller|lotus` starts at one part. The automated player knows every answer and needs 2 min 43 s. `tests/saving.gd` checks the way in from Chapter 2 and back, and a save half-way. A script that tried rushes and leaps could not get out of the pools without what floats. One person has played part of it.
