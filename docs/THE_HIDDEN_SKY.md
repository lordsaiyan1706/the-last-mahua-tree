# The Hidden Sky

First version, 2 Jan 2027 (0.90). Between The Ridge of Winds and Chapter 4. `game/scenes/deep.tscn`, `game/src/deep.gd`. Art: `art/studio/deep.py`, `scene_deep.py`; shaders `hidden_sky`, `vein`, `still_water`.

**One idea:** what you carry opens some things and shuts others. Fireflies come into her basket, and then she is the light: pale caps open where she comes, and roots that are afraid of light close.

**Where.** From the highest place of the journey to the lowest, 13,600 px down. On the ridge the old man said *"You can only open your hands."* Here the player does it.

| Part | What she does | New thought |
|---|---|---|
| The brink | a hole in the forest at night. The picture looks down and finds no floor | let yourself fall |
| First room | dark. Fireflies in a corner come into her basket; caps open and carry her over a wall | bring the light |
| Second room | roots bar the way while she shines. A flower like a bell keeps what is given to it | leave the light behind |
| Third room | the caps need light, the roots need dark. There are two bells. The nearer one stands too close to the roots | it matters **where** you leave it. The wrong bell can be undone: take the light back, caps lead home |
| The hall | she sails out of the roof into something that has no walls, and is the only light in it | |
| Under the root | she stands in still water under the root of the last Mahua. *Open your hands* | |
| The hidden sky | light goes up the veins of the root; glow-worms wake over the whole hall, and the water shows them again | |
| Up | whoever stands in the fireflies is carried along the root and through the roof | |

62 flowers, 4 feathers, 5 lights. Nobody can die here, and nothing can be lost for good. No foe, no word of story.

**Why it matters later.** The root is the Mahua's. It is alive down here while above everyone thinks it is dying. Nothing says so.

Glow-worms light real caves, but none known to us in central India **[REVIEW]**: this place is invented.

## Testing
`tests/deep.gd` plays all of it, **also the wrong way in the third room and back out of it**: 39 checks. `-- --from=third`, `--from=hall`, `--from=wake`.
Not tested by people yet. Watch for: do they try the near bell first, and do they understand why it did not help?
