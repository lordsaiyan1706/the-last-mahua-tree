# Visual Evolution: from decorated to cinematic

27 Dec 2026. The forest moves from an evenly decorated illustration to a painted, sunlit place, with the same tree,
the same Traveller and the same ornament. The first version is kept and can be compared live.

| First version | Evolved |
|---|---|
| ![before](../art/concepts/evolution/before.webp) | ![after](../art/concepts/evolution/mahua_glade.webp) |

**Compare in the game: press V.** It switches between `scenes/golden.tscn` (now the main scene) and `scenes/forest.tscn` (the first version, unchanged).

## 1. The idea
Everything used to be drawn the same way: ink line plus pattern. Nothing stood out, because everything did.
Now nature is painted without line or pattern, and **ornament is reserved for what carries meaning.**

| Ornamented | Natural |
|---|---|
| The Mahua: ribbons, leaves, flowers | Ordinary trees, bark, moss, foliage |
| The earth where its roots reach, fading into plain soil | Logs, stump, roots, grass, ferns, mushrooms |
| The Traveller; Baghdev; later animals and landmarks | Air, light, distance |
| Glowing seed lamps in old places, shaped like Mahua flowers | |

## 2. What the references gave us
We took qualities, not compositions. The reference pictures are other studios' games, so they are not stored in this repository.

- **Golden woodland** guides normal forest: sun behind the trees, shafts, mossy fallen timber you walk on, dark leaves framing the view.
- **Old root vault** guides mysterious places: great roots as architecture, deep shade, small warm lights, ember air against teal shadow.

## 3. What was kept, refined and replaced

| Piece | Decision |
|---|---|
| Mahua shape, ribbons, ornament, leaves, flowers | **Kept.** Bark relief, moss at the roots, shade side and sun side laid over the same painting. A deeper natural crown added behind the painted leaves. |
| Fade and bloom | **Kept**, and now the sunlight fades too |
| Traveller and her movement | **Kept unchanged.** Only light was added. |
| Patterned earth | **Kept, limited** to the Mahua's roots |
| Sky, far and mid trees, plants, front leaves, vine | **Replaced** in the new scene; still used by the first version |

## 4. Three places in one walk

| x | Place | Light |
|---|---|---|
| 0 to 2300 | Golden woodland: fallen log over a hollow, saw-cut stump | gold air, olive shade |
| 2300 to 3900 | The Mahua's glade: the camera steps back to show the whole tree | brightest |
| 3900 to 6144 | The old root vault: seed lamps, pale mushrooms | ember light, teal shade |

## 5. Depth, back to front

| Layer | Follows camera | Contents |
|---|---|---|
| Air | fixed | glow of the sun (shader, no picture) |
| Distance | 80% | pale blurred trunks, crowns, bushes, mist, shafts |
| Far | 56% | trunks, crowns, undergrowth, mist, shafts |
| Near | 26% | full trees and shrubs, light mist, shafts |
| Path | 0 | everything she can stand on or pass, the Mahua, the vault |
| Front | -32% | near-black soft leaves at the edges of the frame |
| Lens | fixed | darkened corners |

## 6. How she belongs in it
- Sun and shade fall on her as she walks; lamps warm her from their own direction.
- The ivory outline is kept but lit: gold toward the light, sinking into the air on the far side.
- One soft shadow under the body, a darker one under each foot, both following the slope and fading as she jumps.
- Grass and ferns lean away as she passes; leaves scatter from running steps.

## 7. Playability rules
1. What you can stand on is sharp, mossy on top, and catches light along its edge.
2. Background is always hazier than the path. Front leaves stay at the edges and never hold still over her.
3. Decoration has no collision: only the path, the log and the stump do.
4. Behind her there should be light or haze, not detail.

## 8. The pieces
All in `game/assets/environment/golden/`, each its own picture and its own node in the scene.

| Group | Pieces |
|---|---|
| Trees | `trunk_a b c`, `canopy_a` green, `canopy_b` gold, `canopy_c` rust, `bough` |
| Ground | `ground_0 1 2` (one continuous path), `fallen_log`, `stump` |
| Old places | `root_arch`, `seed_lamp`, `mushrooms_1` |
| Plants | `bush_0 1`, `fern_0 1`, `tuft_0 1 2`, `sapling`, `mushrooms_0` |
| Mahua | `mahua_wood`, `mahua_crown`, `mahua_leaves`, `mahua_flowers`, `mahua_leaves_dry` |
| Particles | `leaf`, `petal` |
| Lens-blurred copies | `*_far`, `*_mid`, `*_soft`: small pictures for distance and for leaves against the lens |

Haze, wind, tint and light are added by the engine, so one trunk serves near and far.

## 9. Making more
```bash
python3 art/studio/golden.py
```
```bash
python3 art/studio/scene_golden.py
```
The first paints the pieces (add a name to paint only some). The second places them and writes the scene;
once you start moving things by hand in Godot, stop running it, because it overwrites the scene.
