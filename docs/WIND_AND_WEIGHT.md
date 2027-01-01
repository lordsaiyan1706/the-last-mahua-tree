# Wind, weight and small lives (0.75)

Asked for by the lead, 1 Jan 2027: a forest that lives by itself, in which plants have weight. Nothing of the levels, the play, the camera or her own movement was changed.

## What the audit found
- **One movement for everything.** All 2,700 or so plants, from a blade of grass to a crown, used the same two sine waves with another strength. A gust was one soft hump that lifted all of them together.
- Measured on film, grass and ferns hardly moved at all, even in a gust.
- 365 bushes and 63 ferns in the distance, the moss under logs and platforms, and the mushrooms stood still.
- Grass gave way to her and was back at once: no swing, no memory.
- Butterflies "rested" in the air. Leaves fell from nowhere.
- Trunks were flat: as light at the edge as in the middle.

## How it works now
| File | What it does |
|---|---|
| `src/air_of.gd` | **the wind**: a breeze that comes, goes and sometimes drops altogether; a direction that turns; gusts that travel at 1500 px a second from either side; winds that stay in their place (storm gaps, screens on the ridge, the windy stretch of Chapter 4); no wind in caves |
| `src/flora.gd` | **what each plant is made of**, by its name: how fast it swings, how soon it rests, how far it bends, which part is held, how late it notices, how its leaves tremble |
| `shaders/depth.gdshader` | **works it out**, on the graphics card: a damped spring for what stands, a pendulum for what hangs (its length says how fast). The free end follows later than the base |
| `src/stir.gd` | **what she does to it**: 96 small springs along the ground. Grass bows before her, swings back over the middle and comes to rest; a landing runs outward |
| `src/habits.gd` | **small lives**: a flower opens when it is calm, sooner if she stands still beside it; mushrooms let dust go when the ground shakes or a gust comes; a gust takes a few leaves from real crowns, they rock down and lie there until the next one |
| `src/life.gd` | butterflies come down on real leaves, fold their wings, are carried by the leaf, and are off when she or the wind comes |

**Order in a gust:** grass at once, ferns 0.12 s later, bushes 0.22 s, bamboo 0.28 s, crowns 0.4 to 0.5 s. Trunks never, except in a level that is `weighty` (0.82, Chapter 1): there they sway with their crowns.

**Trunks:** lit on the side of the sun, turning into shadow on the other, dark at the foot. The roundness comes from a very soft copy of the trunk's own outline (its mipmaps), so the brushwork stays. Plants are dark where they leave the ground.

## Rules
- **Calm is part of it.** Three breezes in ten are almost nothing, so that the next one is seen.
- **Never many things at once:** 10 leaves, 40 specks, at most 14 flower places in a level and none in the dark ones.
- **No sound was added.**
- **Baghdev's scene is as it was:** no gust sets out on the way to him or while he is there, and nothing new flies, falls or opens.
- The flower is drawn after the bhui champa (Kaempferia rotunda), which comes out of the bare forest floor in the hot season. It means nothing in the game. **[REVIEW]** by someone who knows the plant.

## Changing it
All weights are in one table, `KINDS` and `HANGS` in `src/flora.gd`. For a gust on call: `place.gust(1.0)`. Test: `game/tests/breeze.gd`.

## What it costs
In software rendering (the only kind possible here) a picture takes about 0 to 15 % longer than in 0.74, depending on the place; the processor's part is unchanged. On the lowest quality ("Mist and rays of light: none") trembling, unlike blades and round trunks are left out. Not measured on a phone.

## No mist (0.85)
Sheets of mist and a light that reads the screen were tried in 0.84 and taken out: the lead did not want them, and nothing may read the screen before she is painted, or the water shows a picture without her.

## Three weathers (0.87)
`air_of.gd`, table `WEATHERS`. One wind for everything; the weather says how it is.

| | The breeze | Gusts | What one sees |
|---|---|---|---|
| **calm** | 0.05 to 0.22 | weak, every 13 to 24 s | the end of the scarf, a thread of hair |
| **breeze** | 0.38 to 0.85 | every 7 to 15 s | cloth flows, grass and flowers bow |
| **strong** | 0.95 to 1.35 | hard, every 4 to 8 s | everything leans, leaves fly |

It changes by itself every 26 to 52 s, slowly. How often each comes is a matter of the place (`SKIES` in `place.gd`): the ridge is mostly strong, the Lamp Road mostly calm. On call: `place.air.becomes(&"strong")`. On the way to Baghdev it is always the breeze of before, and near him the air stands.

## Water with weight (0.89)
Until now the surface was three small quick ripples, and whatever fell in left a mark that was only drawn.

- **A surface that moves** (`water.gd`): a row of columns, 20 px apart, 192 round the middle of the picture. Each is pulled by its neighbours and by its own weight. Pressed down here, water comes up beside it: none is lost. Waves run about 310 px a second, come back from the banks, and die away. Under it a long slow swell.
- **What moves it** (`press`, `splash`): she falls in, swims, treads, wades and leaps out; stones; leaves, logs and turtles afloat, which also ride on it; fish, birds and the lamp; and falls, which keep the water at their foot boiling.
- **Falling in:** a hollow, a crown to both sides, then the column as the hollow closes, and the drops that come back. Air goes down with her. The higher the fall, the deeper the sound.
- **She in it:** she goes deeper, and the water bears her up again. She gathers way and glides on. Top speed is as before, and she is under way in a quarter of a second. Wading slows her to three quarters. Out of the water it runs off her for a while.
- **Looks** (`water.gdshader`): a dark lid with the sky on it, that is its thickness; a shadow under it; what lies below a wave is pushed aside; foam only where the water was torn. **Falls** (`falls.gdshader`): thick slow sheets with quick threads over them.
- **Cost here:** 0.04 ms a step, and nothing while it lies still. Not measured on a phone.

Checked by `game/tests/heavy.gd`.
