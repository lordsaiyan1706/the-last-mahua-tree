# Chapter 5: The Lost Patterns

It is followed by [The Stepped Well](THE_STEPPED_WELL.md).

First version, 28 Dec 2026; the Watcher comes back since 0.33. `game/scenes/chapter5.tscn`. An old settlement of sandstone and mud that the forest has taken.

**One idea: Remember.** Press B (Y on a gamepad or phone) and for 6.5 seconds the place is what it was. Press again to let go. Six small lights round her are her breath. What she changes then is different now.

| x | Place | What she works out |
|---|---|---|
| 960 | The stone | she learns to remember |
| 1750 | The passage | rubble now; an open gateway then |
| 2300 to 3650 | The bridge | it stands only then |
| 4060 to 4860 | **The tower** (0.95) | she climbs it through both times, and sees the whole place alive: see below |
| 5050 to 6010 | The tank | dry and too deep now; full of water then. Swim up, leap out |
| 6700 | The sapling | tend it then, and a great tree stands there now |
| 8320 to 11080 | The slabs | now, then, now, then: she changes time in the middle of a leap (time slows a little) |
| 11250 to 15050 | **The Watcher** | it lies asleep in an old hall, faded like a worn painting. When the light at 11250 is lit it wakes, and its colours come back. Stand behind a pillar when its eye comes, now and in a memory |
| 15350 to 20200 | **The Watcher comes back** | it follows light: see below |
| 20770 to 22360 | The stone and the door | roots hold the stone now. Push it then; it stays where she left it |
| 22770 to 27370 | The chase | rubble, a lost bridge, and a gate that was shut then but is open now |
| 28920 | The wall | the patterns come back, and the colours with them |
| 30090 | The last corner | a fifth picture paints itself: a well. She lays her hand on it (0.34) |

She cannot let go of a memory while she stands inside something that is solid now: it waits for her.

## The tower (0.95)
It stands across the flat stretch between the bridge and the tank; there is no way round it. Earth walls and timber, no bricks. She leaps 258, and 488 with the second leap: each storey is higher than that, so each step is needed.

| Storey | What she works out |
|---|---|
| 694 to 20 | steps stood here then |
| 20 to -860 | half the way is then (two steps), half is now (a root, and the hole the years made in the ceiling). Between them a stone that stands in both |
| -860 to -1640 | a hoist. Then, somebody pulls it up as soon as she stands on it, but a wall stands beside it. Let go up there: now the hoist hangs where she left it, and the wall is gone |
| the top, -1640 | first she sees what is left of the place. She remembers, and all of it is there: houses, smoke, people, the full tank. Her breath lasts as long as she looks. Then it is gone again |

- If she does not remember by herself it comes after nine seconds, or when she is about to leave. Nobody goes on without it.
- Over the mast of then, one more feather: y -2270.
- Who falls after that wakes on the top until she reaches the next light. A save from before 0.95 that is past it stays past it.
- What the tower was for is not said. **[REVIEW]** The homes and people are those of the opening (docs/VILLAGE_RESEARCH.md); nobody prays, there is no shrine and no feast.
- Code: `game/src/tower.gd`. Art: `art/studio/tower.py`. Music and rope: `art/studio/sounds_095.py`. Tests: `chapter5.tscn -- --from=tower` and `-- --from=towerodd`.

## The Watcher comes back (0.33)
**One rule more: it follows light.** People once kept lamps burning here. She goes back in time, touches a lamp, and lets go: now it burns for 12 seconds, and the Watcher goes to look into it.

| Step | Place | What she works out |
|---|---|---|
| Shown | 15740, a painted slab | a hand at a lamp then; the Watcher bent over it now |
| Safe try | 17200, the gate | It stares through a hole. Then, a barred gate stood here, so remembering does not help. The lamp behind her (16100) draws it away, over her head |
| Turned round | 19700, the wall | Too heavy for her in both times. With the lamp at its foot (19440) the Watcher comes, and puts one hand through the wall |
| Mixed | 18130, the other lamp | Now it stares at its own hole. She must draw it back again, hide while the light passes over her, and run |

- While it stares, being seen takes 0.3 seconds, not 0.85: no running or rushing through.
- A lamp she lights in a memory burns only once she is back: until then the Watcher stays where it is.
- One flame at a time. If a lamp goes out she can light it again; nothing can be lost for good.
- Gentle journey: lamps burn half as long again.
- Source of the idea: number 16 in [LONGER_GAME_RESEARCH.md](LONGER_GAME_RESEARCH.md), with its four steps (Hayashida).
- Everything after it lies 5120 further on than before; saved journeys are carried over (`_older_save`).

**The Watcher** is glimpsed from afar in Chapters 1 and 2. It is this game's own invention: not an animal, spirit or deity of anyone's.

## How she meets it (0.46)
The lead's scene, 30 Dec 2026. It happens once, in about twelve seconds, and is remembered in the saved journey.

1. An old painting stands at the way in (11480): the Watcher, and the people of the place standing with it. Its colours are nearly gone; the nearer she comes, the more the lamp beside it brings out.
2. She stops before it. The birds fall silent, and the lamp flickers and dies.
3. It grows dark. In the hall behind, an eye opens slowly, and turns to her.
4. The light comes back, and colour runs through the body it belongs to. It is the one in the painting.

Until then it lies in the dark and is hard to make out. In a memory the painting has all its colours. Code: `_beside` and `_meet` in `game/src/chapter5.gd`; painting: `together()` in `art/studio/chapter5.py`, made with the game's own Watcher (`watcher_pose.webp`), so that it really is the same.

**[REVIEW]**
- The people stand with it as with a neighbour: a child touches its hand, someone holds a lamp, two bring baskets of flowers. Nobody bows or prays, and it is not a rite. What it was to them is not said.
- Who left the lamp burning now is not said either.

## The Watcher's body (0.44)
After the lead's picture: one head with a large eye, a small smile and two leaves for ears; a long neck; one long body; four thin limbs with curved claws; a tail in an S. Indigo, burnt orange, forest green, mustard, warm gold.

| | |
|---|---|
| Painting | `art/studio/watcher.py` paints every part straightened out, at 1.6 dots to the unit: bands of leaf veins, fine slanting strokes and dots that run the way the body runs |
| Bending | `Ribbon` in `game/src/watcher.gd` bends each painting along a curve, every frame. So the patterns bend with the body and are never laid over it |
| Light | `game/shaders/watcher.gdshader`: the light comes from the side the curve really faces |
| Moving | the head goes first, the body follows, each hand stands still until it is left behind and then steps, never two of a kind at once. It breathes, blinks, its tail sways, and the eye follows what it looks at |
| Waking | asleep it is pale and flat. The colour runs from its head to its tail in 3.4 seconds while it gets up. Until it is up it cannot see her |
| The hall | two old piers with paintings of deer, birds, a fish and a tree, creepers, mist, a little warm sun (`hall()` in `chapter5.py`) |
| Far off | the same Watcher, small and pale, in Chapters 1 and 2. In Chapter 2 it walked along the river bed, under the water; now it walks along the far bank |

### It is in the memory too (0.45)
The lead played 0.44 on a phone and found the hole: whoever kept pressing Y walked past it, because it was gone in every memory. Now:
- In a memory it is a dark shadow of itself, and out of its eye falls darkness, not light.
- It moves and sees there just as it does now, just as fast. What it has noticed it does not forget when she changes time.
- The same pillars hide her in both times. The lamps are still the reason to remember here.
- The test does what the lead did (`--from=watcher --cheat`): pressing all the time, and staying inside one memory. In 0.44 one memory was enough to get through; now she is seen each time.

**Left out of the lead's picture on purpose:** the stick people and the hunt on its walls. They look like another people's art (Warli), and a hunt says something this game has not decided to say.

## For you to decide **[REVIEW]**
- **The picture of the Watcher:** the lead made it with AI (said 30 Dec 2026). Still to do before sale: note which AI tool and plan, check that its terms allow selling, and have a Gond painter look whether the creature is too close to someone's known painting.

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
