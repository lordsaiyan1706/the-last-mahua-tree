# The Last Mahua Tree: overhaul, version 0.90

**0.97, a fault you found:** the cinema bars are there on phones too, sized to the screen, with the words inside the lower one. Tested: `tests/bars.gd`.

**0.96, your own music:** in the opening, in every memory and at the end. Each memory starts the next melody from its first note. Tested: `tests/recall.gd`.

**0.95, Chapter 5:** a ruined tower, climbed by changing between then and now. From its top she sees the dead valley, remembers, and the whole settlement is alive below her. New art, one new piece of music, one new sound. Files: `tower.gd`, `then_art.gd`, `tower.py`, `sounds_095.py`. Tested: `chapter5.tscn` with `--from=tower` and `--from=towerodd`.

**0.94, a fault you found:** the stream of The Lamp Road has its water again. Tested: `tests/waters.gd`, all 18 waters.

**0.93, The Lamp Road:** the road breaks over a deep gorge, the lamp falls into it, and a giant root carries her and the lamp out of it and over the forest. New art, one new sound, one new piece of music. Files: `lamps.gd`, `grower.gd`, `lamp_road.py`, `scene_lamps.py`, `sounds_093.py`. Tested: `tests/lamps.tscn` with `--from=gorge` and `--from=odd`.

**0.92, two faults you found:** after a fall, everything since the last "Game saved" is gone, so flowers hang there again; and every next level begins at its beginning. Files: `chapter.gd`, `journey.gd`, `foe.gd`, `basket.gd`. Tested: `tests/rollback.gd`, 16 checks.

**0.91, asked for by you:** The Hornbill Tree now comes **after Chapter 3**, before The Ridge of Winds. The chick no longer lends a second leap: that is the Bamboo Realm's gift. A journey saved at the tree in 0.90 goes on at Chapter 2, and the tree comes later. Files: `journey.gd`, `lamps.gd`, `chapter3.gd`, `nest.gd`. Tested: `joined`, `nest`, `menus`.

2 January 2027. What was looked at, what was changed, where to see it, and what is **not** done.

**Read this first**
- "Tested" means: an automated player played it in the real game, or a test measured it. I also looked at it in pictures. **I cannot hear**: sounds were chosen by measuring. **No person has played 0.90**, and it has not run on a real phone.
- The greatest change is two new levels. Of the eleven old levels, four got a new high place; the others kept their layout (section 1 says which, and why).

| In short | |
|---|---|
| Two new levels | The Hornbill Tree (up), The Hidden Sky (down) |
| One encounter of a new kind | the father hornbill: he attacks, he is the ladder, he is healed, he carries her |
| The basket | fills, gets heavy, and feeds animals who show her secrets |
| Gliding | dive and swoop; a new sound for every part of it |
| The storm | its sound made anew |
| Running | the old run is back, as you asked |
| Four lookout trees | the Mahua is seen from far, each time nearer |

---

## 1. Every level inspected

| Level | What I found | What was done in 0.90 |
|---|---|---|
| Chapter 1 | strongest old level: chase, hidden place, hollow. Ways at two heights exist | storm sound anew, basket, dive. Layout kept |
| The Lamp Road | one good idea, well taught; almost all of it on one height | layout kept |
| **The Hornbill Tree** | did not exist | **new** |
| Chapter 2 | flood, well and falls already go up and down | layout kept. A lookout tree was tried at x 11,300 and **taken out again**: from it one could fly over the river stone and the flood |
| The Water Stairs | climbs pool by pool; the walls look more like brick than the rest | not changed. Repainting them is still open |
| Chapter 3 | tower and ride are strong; the stretch between x 4,500 and 7,600 is flat | **lookout tree** at x 5,150 |
| The Ridge of Winds | high and open; ended by walking to the next chapter | now falls into The Hidden Sky |
| **The Hidden Sky** | did not exist | **new** |
| Chapter 4 | its first third is flat | **lookout tree** at x 1,050. Baghdev's scene (x 21,000 to 28,600) is untouched |
| The Night Garden | starts flat | **lookout tree** at x 950 |
| Chapter 5 | strong idea (remember). Flat beginning | a lookout tree was tried at two places and **taken out**: one hid its own steps behind a wall, the other threw her into a chasm. Layout kept |
| The Stepped Well | already the most vertical old level | layout kept |
| Chapter 6 | long empty walk at the start | **lookout tree** at x 980 |

## 2. Levels modified
`chapter3`, `chapter4`, `garden`, `chapter6`: a lookout tree each.
**File** `game/src/lookout.gd`, art `art/studio/lookout.py` → `game/assets/environment/lookout/`. **Why** flat places with no reason to look up. **Where** see table. **How to test** climb its seven boughs; stand in the crown. **Tested** yes, `tests/lookout.gd`, each of the four: climb, view, feather, sail down. **Limits** in Chapter 3 the far ridge is only faintly seen between the bamboo.

`chapter3` → next level is now `nest` (0.91); `ridge` → next is `deep`. Old saves stay valid; who is already further does not pass the new levels unless they choose them under **Chapters**.

## 3. New levels and sections
| | Files | How to see it | Tested |
|---|---|---|---|
| **The Hornbill Tree**, 7,900 px up and 25,000 px through the sky | `game/scenes/nest.tscn`, `game/src/nest.gd`, `hornbill.gd`, `chick.gd`; `art/studio/nest.py`, `hornbill.py`, `scene_nest.py`. [docs/THE_HORNBILL_TREE.md](docs/THE_HORNBILL_TREE.md) | Chapters, under The Bamboo Realm | yes, root to waterfall, 45 checks (`tests/nest.gd`) |
| **The Hidden Sky**, 12,700 px down | `game/scenes/deep.tscn`, `game/src/deep.gd`; `art/studio/deep.py`, `scene_deep.py`. [docs/THE_HIDDEN_SKY.md](docs/THE_HIDDEN_SKY.md) | Chapters, under The Bamboo Realm | yes, also the wrong solution and back, 39 checks (`tests/deep.gd`) |

An automated player that never hesitates needs 3½ and 3 minutes. People will need longer; how much is not known. **The game is not yet 3 to 4 hours long**, and I do not claim it is.

## 4. Redesigned levels
None was torn down. I judged that two new levels with an idea of their own give more than seven reshuffled ones.

## 5. Vertical routes
The Hornbill Tree outside, inside and in the crown; a side way over boughs at its left; The Hidden Sky's four shafts, rooms and hall, and the way up along the root; four lookout trees with a long sail down. Every feather of the new levels is proved to be reachable (`tests/secrets.gd`; that test found one that was not).

## 6. Puzzles and mechanics
| What | Where | File | Tested |
|---|---|---|---|
| A bill as a step: bait him to where you need it | Hornbill Tree | `nest.gd` (`CRACKS`, `_strike`) | yes |
| Carry light; leave it; it matters where | Hidden Sky | `deep.gd` | yes |
| **Dive and swoop** under the scarf: lean down, let go; you get 44 % of the fall back, never more than 210 px | everywhere | `traveller.gd` | yes, `tests/dive.gd` |
| **Feeding**: three flowers for a langur or deer, and leaves show the nearest hidden feather | wherever they live | `basket.gd`, `gentle.gd` | yes, in seven levels, `tests/basket.gd` |
| Flying on his back | Hornbill Tree | `nest.gd` (`_fly`) | yes |

## 7. Bosses
**The father hornbill.** Grey, because the Fade has been on him. No health bar. His dives end in old wood if you stand before it; stuck, he can be freed of a knot of briar; three times, and his colour returns in pieces. Then he saves you. Place: the limb before the nest, y −6,400. Tested: yes.

## 8. Cinematics and camera
- The picture climbs the whole tree and comes down to the chick.
- Out of the hollow: the sea of leaves and the lamps.
- He sits before her. · The chick comes home. · He remembers; the limb breaks; the fall; the catch.
- The brink. · The hall, where the picture opens until she is a spark. · Her hands.
- From every lookout crown the picture opens toward what is far away.

All of them happen where you stand; control comes back at once. Between levels there is only the golden petal, as you want it. Seen in pictures: yes. Seen by a person in motion: no.

## 9. Movement and animation
- **The old run is back** (`puppet.gd`, as in 0.88). The sprint of 0.89 is out. Kept: the heavy water, the basket.
- Dive: the scarf draws in, and fills again on the swoop.
- She rides, falls and is carried with her own poses.
- The hornbill: bending wings whose tips come late, a tail and head on springs, a bill that opens. The chick hops to meet her, looks at what flies over, and feels every landing.

## 10. Environment animation
New plants that answer: caps that unfold, roots that creep shut, bells that take light, a lake that shows everything and rings where she steps, 3 depths of glow-worms, leaves that fly where he passes. In the older levels the plants are as in 0.89. **Not done:** new behaviour for the grass and branches of the old levels.

## 11. Sound
Made with ElevenLabs (your Creator plan): **about 9,900 credits** of the month's 122,154. Every prompt and recording: `art/sfx/prompts.json`. Cut and mixed by `art/studio/sounds_090.py`.

| | New files (`game/assets/sound/`) |
|---|---|
| **The storm** | `chase` (clay pot drums, loose skin, bamboo sticks, a bowed drone), `fade`, `air_fade` (groaning wood, rolling leaves), `storm_wakes` (a wooden horn far away), `storm_call_0…2` (it calls from where it is, behind you) |
| **Gliding** | `glide_open_0…2`, `glide_air` (slow), `glide_fast`, `glide_turn_0…1`, `glide_close_0…1`. The old `scarf_up`, `scarf_air`, `scarf_down` are not used any more |
| Hornbill and chick | `wing_*`, `horn_*`, `hen_call`, `chick_*`, `burr_out` |
| The Hidden Sky | `swarm`, `bell_takes`, `cap_*`, `shy_*`, `root_wakes` |
| Music | `flight` (the flight at sunrise), `hidden`, `hidden_wakes` |

The storm is inspired by instruments of wood, clay and skin. **It is not Gondi music and must not be called so.** Judge it with your ears: if one sound is wrong, name it and I change that one.
Not done: new beds of sound for the old levels; they were made anew in 0.82 to 0.84 and measured again only by the tests.

## 12. The basket
It is on her back, woven, drawn in every direction she turns, **a quarter larger than before and further out**, so that one sees it behind her arm and scarf. The chick looks out of it backwards. Flowers lie in it: after 24 it is full. Full, it swings more slowly. Each flower makes a small sound in it, lower the fuller it is. Animals eat from it. The chick and the fireflies ride in it. Files: `basket.gd`, `puppet.gd`, `art/studio/maiden.py`.

## 13. Visuals
Painted for 0.90, all with our own brush (`art/studio`): the giant tree outside and inside, its shelves, the nest, the hornbills, the forest from above, two skies that turn into each other, a cliff with a waterfall, earth walls, caps, bells, roots, the great root with its veins, the lookout tree. Marks follow [docs/GOND_ART.md](docs/GOND_ART.md): dots and dashes, no meaning claimed.

## 14. Technical
`traveller.gd`: a hook `borne` for everything that carries her. `chapter.gd`: basket and lookout trees in every level. Saves hold what was fed, what was broken open, where the light is. New shaders: `greyed`, `hole_light`, `two_skies`, `hidden_sky`, `vein`, `still_water`.

## 15. Bugs fixed on the way
| Bug | Where |
|---|---|
| Langurs fled without a sound: a file name that does not exist | `gentle.gd` |
| A feather nobody could reach (before release) | Hornbill Tree |
| The exit of the hollow was closed by its own wall (before release) | Hornbill Tree |
| A lookout tree let one skip the flood (before release) | Chapter 2, tree removed |
| His pass could begin while she hung in the air, and nobody can dodge that (before release) | `nest.gd` |

## 16. Performance
Time to draw one picture **on this machine, which has no graphics card** (so only the comparison says something), 1280 × 590:

| Place | ms | things drawn | pictures in memory |
|---|---|---|---|
| Chapter 2, pool (old) | 259 | 146 | 439 MB |
| The Lamp Road (old) | 250 | 128 | 221 MB |
| Chapter 1 (old) | 231 | 159 | 444 MB |
| Chapter 6, start (old) | 154 | 84 | 333 MB |
| Hornbill Tree, bark / inside / crown | 119 / 75 / 74 | 80 / 66 / 69 | 298 MB |
| Hidden Sky, room / hall awake | 72 / 70 | 70 / 56 | 261 MB |

The new levels cost less than the old ones. The flight with six birds and a real phone were not measured.

## What is not done
1. Eleven old levels are not rebuilt. Seven have no new ground at all.
2. The brick walls of The Water Stairs and The Stepped Well.
3. 3 to 4 hours of play.
4. A test by people, by ear, and on a phone.
5. An elder's or Gond artist's view on the new pictures, above all the hornbill and the root **[REVIEW]**.

## How to test it yourself
Get the newest version, open it in Godot, and choose the level under **Chapters**:
```bash
git pull
```
All automated players: the headers of the files in `game/tests/` say how each is started, for example:
```bash
godot --headless --fixed-fps 60 --path game res://tests/nest.tscn
```
