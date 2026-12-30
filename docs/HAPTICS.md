# What the hands feel

First version, 0.49, 30 Dec 2026. `game/src/haptics.gd` (the only place that touches a motor), `game/src/touch_score.gd` (what is felt), `game/tests/haptics.gd`.
**No person has felt it yet, and it has not been tried with a real controller.** The strengths are reasoned, not tested by hand.

## The idea
The hand is told three things, and nothing else: **what she touches, how heavy the world is, and when something answers.**
Two motors, two voices. The weak one is fast and fine: her hand, cloth, light, living things. The strong one is slow and deep: weight, stone, water, and what is greater than she is.

| Rule | Why |
|---|---|
| Nothing is felt that is not also seen or heard | who cannot feel it, or turns it off, misses nothing (XAG 110) |
| Only her grandmother's knock beats like a knock: two quick, one after a breath | the hand may know her before the player does. Not even a heartbeat comes in pairs; a test watches over it |
| What frightens takes something away | near the Watcher her own hands grow quiet. What is left is its weight, one paw at a time, and a thin thread while its light is on her. Just before it has her: nothing |
| What she remembers has no weight | in a memory the strong motor is almost gone, and comes back with her |
| New ground is felt for four steps, then she knows it | walking is not an event |
| What repeats and what goes on grows fainter | as skin does. Only the grey behind her does not |

## Where nothing is felt, on purpose
Walking on known ground. Jumping on level ground. Gliding in still air. Flowers. Menus. The storyteller. Baghdev: from the moment he is near nothing at all, not even a landing. While her grandmother hums. The great leap over the gorge. The breath before the Watcher's eye opens.

## Level by level
| | |
|---|---|
| Chapter 1 | almost silent until the first flower wakes the forest. Warm air under the scarf. The grey: nothing while she is well ahead, heavier the nearer it is |
| The Climbing Water | water let in, stones dragged, a stream under her palm |
| Chapter 2 | strokes, the flood, the log rolling under her. Her chest when her breath runs out: single, sooner every time |
| The Ridge of Winds | her body is lighter, the wind stronger: gusts pull at the open scarf |
| Chapter 3 | thunder when it is heard, not when it flashes. Bamboo drawn like a bow. Three hooves and a leap, then the gorge: nothing |
| The Lamp Road | small: a lid, a flame that catches, the lamp rolling |
| The Lantern Garden, Chapter 4 | the least of all. Light opening. Then Baghdev, and nothing |
| Chapter 5 | drawn into a memory, and the weight of today coming back. The lamp flickers in the hand, dies; nothing; one long breath |
| The Stepped Well | the two times, stone on stone, the water coming back |
| Chapter 6 | the tree's drafts, its heart once. The last petal pulls at her hand as long as it is held. Then the knock |

## How it works
- **`Haptics.play(what, power)`**: a signature, once. **`Haptics.feel(what, weak, strong, texture)`**: something goes on; said every frame, it melts away by itself when nobody says it any more. **`Haptics.still(seconds)`**: nothing.
- **Most signatures begin with the sound of the same thing** (`Sound.began`, table `HEARD`), at the loudness it is heard with. So levels hold no vibration calls, and a new sound can be given a feel in one line. The rest is read from her and from the level in `touch_score.gd`. The only call elsewhere: the Watcher's paws.
- Four ranks (place, body, event, moment): the higher pushes the lower aside to about a third. Where several meet, the greatest is felt and the others only colour it.
- `PLACES` says how much of each there is in each level.
- Messages at most 31 times a second, each lasting 0.16 s: if the game stalls the controller falls silent by itself. Silent too when paused, in the background, or when keys are used. About 12 microseconds a frame.
- The light on a DualSense or DualShock has the colour of where she is: a Mahua flower by lamplight; grey, dark, gold, water. It changes slowly and never flashes.

## Settings > Vibration
Strength 0 (off) to 10, 7 as composed, each step felt at once. **Ground, water and wind** can be switched off by itself, so that only what happens is felt. The page also says which controller the game has found.

## Controllers
| | |
|---|---|
| Windows, macOS, Linux | whatever Godot 4.7 (through SDL 3) can rumble: Xbox, DualSense, DualShock 4, Switch Pro and many others. The faintest strength and shortest pulse are fitted to each kind by its name; these numbers are estimates |
| macOS | vibration needs macOS 11 or later. **Xbox One and Series controllers vibrate by Bluetooth only, not by cable**: a limit of macOS (Godot's documentation) |
| Android | Godot cannot reach the motors of a controller there. Instead the phone itself gives one short touch, only for moments and when she is hurt |
| DualSense triggers, and its finer sound-like haptics | Godot does not offer them. They need an addition in machine code for every system. Not done; the DualSense plays the two-motor version |

## Sources
[Godot: controllers](https://docs.godotengine.org/en/4.7/tutorials/inputs/controllers_gamepads_joysticks.html) and [Input](https://docs.godotengine.org/en/4.7/classes/class_input.html) · [Xbox Accessibility Guideline 110](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/110) · [Game Accessibility Guidelines: haptics](https://gameaccessibilityguidelines.com/include-toggle-slider-for-any-haptics/) (off, a slider, and each kind by itself) · [Housemarque on Returnal](https://blog.playstation.com/2021/05/13/how-housemarque-created-returnals-immersive-dualsense-controller-effects/) (made by sound people, from sound; strength kept for what matters) · Texas Instruments on small motors (they need 20 to 50 ms to turn).
