# Chapter 3: The Bamboo Realm

First version, 27 Dec 2026. `game/scenes/chapter3.tscn`. Follows Chapter 2, or choose it under **Chapters**.

![The ride](../art/concepts/chapter3/the_ride.webp)

## The journey

| x | Place | What she does |
|---|---|---|
| 0 to 1750 | The green grove | the bamboo teaches her to **leap twice**; a living bamboo bows under her and throws her over a wall |
| 2600 to 4500 | The chasm | swings from vine to vine |
| 4500 to 6000 | The bamboo shelf | dead canes spit splinters: strike one and it goes back |
| 6000 to 7600 | Storm wind | glides on gusts, deck to deck, as evening comes |
| 7600 to 9000 | The tower | lifts, a high deck, a throw to the top, into the night and the storm |
| 10060 | The deer | the deer she startled on her first morning. It lets her climb on |
| 10060 to 19600 | **The ride** | full gallop through thunder, the Fade behind: leap gaps and felled bamboo, strike what stands in the way |
| 19600 to 21000 | The gorge | one great leap, slowed down. The deer takes it by itself, whatever she is doing |
| 22400 to 23900 | **The Pale Moth** | it ate the realm's patterns. Three rounds, below |
| | Dawn | its own colours come back, then the bamboo's patterns, then the sky |

40 flowers, 3 feathers, 7 lights.

## New
- **The Bamboo's Wisdom:** a second leap in the air. *"Bend, and you will rise higher than what stands stiff."* My words, not a Gond proverb **[REVIEW]**.
- **Bending:** hold W at a living bamboo, lean the way you want to go, let it bow, then Space.
- **Vines:** jump to one, lean to swing, Space to let go.
- **Lightning** is kept soft on purpose, and **Settings, Lightning flashes** turns it off.

## The Pale Moth
Rebuilt 27 Dec 2026 after your verdict: irritating, and worse for needing the bamboo. The bamboo is gone from the fight.
- It can be hurt at any time. When it is down, blows count more.
- It dives low: leap it, rush through it, or **strike as it comes**, which knocks it out of the air.
- After its attacks it comes down to the ground.
- Three rounds. Each one gives colour back to its wings and patterns back to two of the great bamboos, and it returns angrier.
- Rounds already won stay won if she falls.

The automated player needs 13 seconds playing well, 28 only dodging and hitting it when it is down.

## Left out on purpose
| | Why |
|---|---|
| Bamboo Maiden, Bamboo Guardian | from your concept sheets; in or out is still **[REVIEW]** |
| The deer as a "Forest Guardian" | here it is only the deer from Chapter 1 |
| Where the Pale Moth came from | it leaves the cause of the fading open |
| Baghdev | Chapter 4 is meant to be his, and his rules are yours to write |

The moth's wing patterns and the bands on the bamboo are decoration and carry no stated cultural or religious meaning.

## Testing it
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter3.tscn
```
Add `-- --gallop` or `-- --hunt` to play only the ride or the moth, or `-- --gorge` to reach the gorge in eleven different ways.
