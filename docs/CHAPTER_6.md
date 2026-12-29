# Chapter 6: The Heart of the Mahua

First version, 28 Dec 2026. `game/scenes/chapter6.tscn`. The last chapter, under and inside the great tree, from the end of the night to morning.

| Place | What she works out |
|---|---|
| The last of the night | a quiet walk to the roots |
| **Breath**, x 3900 to 5600 | three columns of warm air blow in turn. Wait, open the scarf, ride from one to the next to the first bud |
| **Weight**, 5700 to 7200 | two pans on one beam. The stone holds one down, so the other stays up |
| **Memory**, 8250 to 9450 | a hollow that is full of water only then; one slab stands then, the next one now |
| **The hollow root**, 9700 to 10800 (0.35) | the heart is awake but has no light: see below |
| The heart, 10800 | opens when she brings it the seed |
| **The climb**, 12100 to 14100, up to y -3420 | the inside of the trunk. The grey rises under her. Shelves of now and then, and the tree's own breath |
| The crown | the last bud. She lets the petal go, the Mahua blooms, and the whole land after it |
| The end of the branch, 12620 | every place she came through. She sits down |

35 flowers, 3 feathers, 7 lights. No fighting.

## The hollow root (0.35)
A seed of light lies in a hollow root. It rises when the tree breathes out and sinks when it breathes in. Boughs like those of Chapter 4 are there only in its light.

| Step | What she works out |
|---|---|
| Shown | she touches the seed and watches one breath |
| Safe try | the first bough is there as long as the seed lies low |
| It costs something | the second only while the seed is up. From it she reaches living wood |
| Turned round | a knot closes the root now; then it was thin. She must be up here **before** she lets the seed through: its light goes with it |
| Mixed | up where the veins pass it takes fire. She takes it, and glides down on the breath to the heart |

- Let through too early, nothing is lost: remember while the tree breathes in, and it comes down again. (The first version could not: it sank too slowly. A test that plays it the wrong way round found that.)
- What she has climbed once stays awake. A missed step costs one step.
- Ideas 18, 17 and 20 of [LONGER_GAME_RESEARCH.md](LONGER_GAME_RESEARCH.md); the last flight is the breath, the light and the scarf together.

## The ending (0.35)
1. **The player lets go.** While the button is held the petal lies in her hand, and the bud answers. Released, it flies, comes back once more, knocks; held and released again, it goes. Nothing says "let go", nothing hurries; if she holds on for long it leans towards the bud. A tap is not enough, but four taps are, for hands that cannot hold.
2. **The blossom** goes through the tree and then in a wave over the forest, from the tree back along the way she came.
3. **She walks** to the end of the great branch, and the picture opens: the well, the painted wall, the night garden, the bamboo and the ridge, the river, the road of lamps, home. Each lights up once with one small sound.
4. **She sits down** when the player wants. Then the last scene.

Pictures: `art/studio/view.py` (the game's own places, made small). Set pieces 17 and 18 of the research, and V20 of [CINEMATIC_RESEARCH.md](CINEMATIC_RESEARCH.md).

## For you to decide **[REVIEW]**
The ending is told in pictures: she lets the petal go into the last bud, the tree blooms, and one scene follows. See [STORY.md](STORY.md).

## Changing and testing it
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter6.tscn
```
Add `-- --from=breath|weight|memory|heart|climb` to start at one part; `--from=heart --clumsy` plays the hollow root in the wrong order first.
