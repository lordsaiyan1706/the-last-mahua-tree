# The Ridge of Winds

First version, 29 Dec 2026: Chapter 3's gusts and bending bamboo, taken further ([LONGER_GAME.md](LONGER_GAME.md), ideas 1, 8, 9, 20, 25 and set piece 6). `game/scenes/ridge.tscn`, `game/src/ridge.gd`.

**Where:** between Chapters 3 and 4, above the bamboo. Open sky, sandstone, golden grass, from late light into evening: the one place in the journey without a roof of leaves. Chapter 4 then begins as it always did: "The wind told her."

**One rule:** a woven screen lets the wind go on along the ground, or sends it up (E). There is no other wind.

| Step | What she does |
|---|---|
| safe | sends the wind up and rides it to a ledge she cannot leap to |
| costly | a gap of 1700: only with the wind behind her |
| turned round | canes bow in the wind and are a bridge. The bridge ends at a wall: she has to stay until the wind lets go, and they throw her up it |
| tall | rides up a tower; there a second screen, that only has wind while the first sends it up |
| costly | up, it turns a wheel that opens a gate far away; along, it carries her there. It cannot do both: open it, turn the wind, and fly before the gate closes (it waits 7 seconds) |
| set piece | two rows of canes bow in a wave, and she runs with it |
| end | lets the wind into the great hollow canes; they hum, and it runs over the whole ridge |

**Fairness:** the first time a screen is turned the camera shows what the wind does now. Canes tremble before they spring. The wind can be seen: pale threads and flying grass. Every feather lets the scarf hold more air. Two painted slabs; words of help after 20 seconds.

## For you to decide **[REVIEW]**
| | |
|---|---|
| The screens, the wheel, the great canes | invented; no meaning is meant. The hum is wind in tubes, not an instrument, and not a tune |
| "You cannot keep the wind. You can only open your hands." | mine, not a proverb |
| The woman who danced here in a red cloth | another thing the story shows and never explains ([STORY.md](STORY.md)) |

## Testing
```bash
godot --headless --fixed-fps 60 --path game res://tests/ridge.tscn
```
`-- --from=gap|canes|tower|waves|last` starts at one part. The automated player needs 1 min 49 s with the end. **No person has played it.**
