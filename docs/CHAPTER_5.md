# Chapter 5: The Lost Patterns

It is followed by [The Stepped Well](THE_STEPPED_WELL.md).

First version, 28 Dec 2026; the Watcher comes back since 0.33. `game/scenes/chapter5.tscn`. An old settlement of sandstone and mud that the forest has taken.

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
| 15350 to 20200 | **The Watcher comes back** | it follows light: see below |
| 20770 to 22360 | The stone and the door | roots hold the stone now. Push it then; it stays where she left it |
| 22770 to 27370 | The chase | rubble, a lost bridge, and a gate that was shut then but is open now |
| 28920 | The wall | the patterns come back, and the colours with them |
| 30090 | The last corner | a fifth picture paints itself: a well. She lays her hand on it (0.34) |

She cannot let go of a memory while she stands inside something that is solid now: it waits for her.

## The Watcher comes back (0.33)
**One rule more: it follows light.** People once kept lamps burning here. She goes back in time, touches a lamp, and lets go: now it burns for 12 seconds, and the Watcher goes to look into it.

| Step | Place | What she works out |
|---|---|---|
| Shown | 15740, a painted slab | a hand at a lamp then; the tall thing bent over it now |
| Safe try | 17200, the gate | It stares through a hole. Then, a barred gate stood here, so remembering does not help. The lamp behind her (16100) draws it away, over her head |
| Turned round | 19700, the wall | Too heavy for her in both times. With the lamp at its foot (19440) the Watcher comes, and one leg goes through the wall |
| Mixed | 18130, the other lamp | Now it stares at its own hole. She must draw it back again, hide while the light passes over her, and run |

- While it stares, being seen takes 0.3 seconds, not 0.85: no running or rushing through.
- While she remembers, nothing moves now: the place she left is the place she comes back to.
- One flame at a time. If a lamp goes out she can light it again; nothing can be lost for good.
- Gentle journey: lamps burn half as long again.
- Source of the idea: number 16 in [LONGER_GAME_RESEARCH.md](LONGER_GAME_RESEARCH.md), with its four steps (Hayashida).
- Everything after it lies 5120 further on than before; saved journeys are carried over (`_older_save`).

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
Add `-- --from=tank|tree|slabs|watcher|lamps|stone|chase` to start at one part.
With `--from=lamps --cheat` the automated player tries to get past the Watcher without the lamps, and stands where one should not.
