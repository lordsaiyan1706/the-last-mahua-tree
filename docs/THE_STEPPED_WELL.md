# The Stepped Well

First version, 28 Dec 2026. Between Chapters 5 and 6: `game/scenes/well.tscn`, `game/src/well.gd`. Made from the lead's research, [LONGER_GAME_RESEARCH.md](LONGER_GAME_RESEARCH.md): use an idea several times, each time in a new way, before inventing another. Remembering was the idea chosen (rank 4 of its top 10).

**A place with a centre.** She arrives at the rim of a great dry well. Three lamps hang in three directions. When all three burn, the water is here again, today, and the way up opens over it.

| Way | Safe | Harder | Turned round | Again, mixed |
|---|---|---|---|---|
| **Garden** (west) | give a seedling water then, climb its tree now | the tree stands in the way of the stone she needs | there was water for **one**: tend the other, and the first never grew | tend the first again to reach the lamp; the last water goes to the island |
| **Kept stone** (east) | the same in both times; also a step to a feather | through rubble, which is open only then | through a gate, which is open only now | left on its plate it was there then too, and holds a door open in the past; all of it again on the bridge |
| **Well** (centre) | the low water of that time lifts her to a ledge | the wheel is broken now, but turned then | the water stood higher, after that: the whole centre changes | it returns to today and catches her when she falls |

**The climb:** the island's tree, slabs that are there now, then, now, then; the old water-bridge with rubble, plate and door; four more slabs; the painted wall.

**Fairness**
- Her memory lasts longer with every lamp (0.7 s) and every feather (1 s): secrets are worth finding.
- A stone caught in a doorway between two times goes home. The fallen stone always leaves room to get behind it. The way to a lit lamp stays open.
- Falls end in water, and from the bridge on she returns to the bridge.
- Three painted slabs show each idea before it is needed: gold is then, blue is now.
- Words of help appear only after 40 seconds without progress (Settings > Help: soon).

**Story without words:** few people wait at the low water then; after the wheel is turned there are jars, a carrier, children. Nobody explains it.

## For you to decide **[REVIEW]**
| | |
|---|---|
| The place | invented. Not a real well, not a shrine; the marks mean nothing. Old stepped wells exist in many parts of India; whether one belongs in this forest is yours to say |
| Its people | the villagers of the opening, at ordinary work |
| Its name and "The water is here again" | mine |
| Its opening and its end | the dry year and one jar; the tree in the still water, with one bud ([STORY.md](STORY.md), 0.34) |

## Testing
```bash
godot --headless --fixed-fps 60 --path game res://tests/well.tscn
```
The automated player knows every answer and needs 5 min 34 s, checks included (Chapter 5: 2 min 59 s). It also tries what must not work: jumping up to the lamp, leaping to the island, leaving a stone between two times. `-- --from=garden|well|east|climb|bridge` starts at one part. **No person has played it.**
