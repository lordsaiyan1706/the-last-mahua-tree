# How she swings (0.68)
The lead: "A little girl with actual body weight swinging through a forest, not a character moving along a predefined animation curve."

No second physics was added. `rope.gd` and `bend.gd` hold the root and the cane, `traveller.gd` (`_swing`, `_bow`, `_hang`) moves her, `puppet.gd` (`_swing`, `hang`, `let_fly`) shows it.

## The root
| | |
|---|---|
| Gravity | the same as in her jumps, so letting go changes nothing but what holds her |
| The pendulum | from where it hangs down to the middle of her weight, 82 px below her hands. Longer is slower: 330, 450 and 620 px take 2.6, 2.9 and 3.3 s there and back |
| Taking hold | what she brought along the arc stays with her; what she brought along the root pulls it taut. She slides down to where it is held |
| The player | leaning adds a third of what gravity does, and only adds up in time with the swing. From hanging still to a good height in 2.4 s. Never level |
| Air | the swing dies away slowly |
| Letting go | the speed she has, along the arc, and a last pull of her arms (330 px/s up). Until 0.67: 118 % of it and 430 |
| A wall | stops her, and throws her back a little |

## Her body
She lies along the root, a little late and a little too far. Heavy at the bottom her arms grow long; light at the top she draws herself up. Her legs reach ahead on the way forward and trail when it turns. Hair, basket, skirt and shawl have the springs they always had, now with her true speed. **Both fists are on the root at every moment**: solved from where the root is, to within 2.5 px. In the air she turns on a little and rights herself.

## The bamboo
A spring with one stiff foot. She climbs it in 0.4 s, then her weight comes onto it: it bows slowly, a little too far, and settles. Jump, and it takes her along for a moment before it throws her: as far as it was bowed. Without her it sways on, its thin end later than the rest. It knows how much room it has beside rock.

## Never inside rock
`_not_in_rock` in traveller.gd: a small capsule asks, every step, whether solid ground is where she is. Eight frames, and she is put at the nearest free place, up before down. What can be jumped through from below does not count.

## The roots
`art/studio/banyan.py`, after the lead's picture: three thin roots of three uneven fibres each, with rootlets and a few leaves, and the limb they hang from.

`tests/swing.gd` measures all of this. `-- --part` of `tests/chapter3.gd` plays it.
