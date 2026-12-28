# Chapter 5: The Lost Patterns

It is followed by [The Stepped Well](THE_STEPPED_WELL.md).

First version, 28 Dec 2026. `game/scenes/chapter5.tscn`. An old settlement of sandstone and mud that the forest has taken.

**One idea: Remember.** Press B (Y on a gamepad or phone) and for 6.5 seconds the place is what it was. Press again to let go. Six small lights round her are her breath. What she changes then is different now.

| x | Place | What she works out |
|---|---|---|
| 960 | The stone | she learns to remember |
| 1750 | The passage | rubble now; an open gateway then |
| 2300 to 3650 | The bridge | it stands only then |
| 5050 to 6010 | The tank | dry and too deep now; full of water then. Swim up, leap out |
| 6700 | The sapling | tend it then, and a great tree stands there now |
| 8320 to 11080 | The slabs | now, then, now, then: she changes time in the middle of a leap (time slows a little) |
| 11250 to 15050 | **The Watcher** | dead wood on three legs with one pale light. Stand behind a pillar when it comes. It lives only now |
| 15650 to 17240 | The stone and the door | roots hold the stone now. Push it then; it stays where she left it |
| 17650 to 22250 | The chase | rubble, a lost bridge, and a gate that was shut then but is open now |
| 23800 | The wall | the patterns come back, and the colours with them |

She cannot let go of a memory while she stands inside something that is solid now: it waits for her.

**The Watcher** is glimpsed from afar in Chapters 1 and 2. It is this game's own invention: not an animal, spirit or deity of anyone's.

## For you to decide **[REVIEW]**
| | |
|---|---|
| "What was, is still under what is." | mine, not a proverb |
| The settlement | a made-up place. Nothing in it is a shrine, and its marks (strokes, steps, dots) carry no meaning |
| Its cinematic, and the woman at the last wall | [STORY.md](STORY.md) |

## Changing and testing it
Ground and buildings: `art/studio/chapter5.py`. Places: `scene_chapter5.py`. Remembering: `game/src/remembers.gd`.
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter5.tscn
```
Add `-- --from=tank|tree|slabs|watcher|stone|chase` to start at one part.
