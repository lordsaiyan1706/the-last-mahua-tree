# The Night Garden

First version, 28 Dec 2026: Chapter 4's light, taken further ([LONGER_GAME.md](LONGER_GAME.md), ideas 10, 11, 12). `game/scenes/garden.tscn`, `game/src/garden.gd`.

**The way in** is a ring of roots with a violet painted flower (`art/studio/ways.py`).

**Where:** in the middle of Chapter 4. At its sixth light, before the road across the sky, her fireflies slip away between the trees and she goes after them. The garden gives her back to that same light, once. Baghdev's scene stays the end of the chapter and is not touched. The garden prepares it: at its end she crosses with no light at all, and in Chapter 4 she then lets her light go.

| Idea | Safe | Harder | Turned round | Mixed |
|---|---|---|---|---|
| **A light left behind.** Flowers like bowls keep the light she sends (B); B again calls it back from anywhere | cross what it shows | send it high (W and B) | **boughs that are there only in the dark**: she must leave her light to cross | one bough of each kind in one crossing |
| **A moonflower on a stone** | push it under the moon: it opens a gate | the gate shuts when the flower leaves; her own light can hold it | turn it: up to a hanging flower and down again | the last hall |
| **Shadow** | the flower on the wall shows a ledge | the same light hides the stairs | a stone in the beam throws a shadow | climb in it, without her light |

**Fairness:** bushes with new fireflies before every puzzle; gates never close on anything; a fall brings her light back to her; one shade on the last crossing, far off. Every feather here keeps the fireflies with her 4 seconds longer. Three painted slabs show each idea: gold is lit, blue is dark. Words of help after 40 seconds.

## For you to decide **[REVIEW]**
| | |
|---|---|
| The place and its flowers | invented; no meaning is meant. The great flower opens like a water lily or lotus: if that says too much, it can be another flower |
| "Some things wait for the light to go" | mine, not a proverb |

## Testing
```bash
godot --headless --fixed-fps 60 --path game res://tests/garden.tscn
```
`-- --from=dark|moon|shadow|last` starts at one part. The automated player knows every answer and needs 2 min 27 s. `tests/saving.gd` checks the way in from Chapter 4 and back. **No person has played it.**
