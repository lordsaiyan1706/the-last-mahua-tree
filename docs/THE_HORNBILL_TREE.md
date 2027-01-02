# The Hornbill Tree

First version, 2 Jan 2027 (0.90). Between The Lamp Road and Chapter 2. `game/scenes/nest.tscn`, `game/src/nest.gd`, `hornbill.gd`, `chick.gd`. Art: `art/studio/nest.py`, `hornbill.py`, `scene_nest.py`.

**One idea:** his bill is the only thing that opens this tree, and where it sticks there is a step. The one who attacks her is also her ladder, and at the end he carries her.

**Where it comes from.** Hornbills really do this: the hen shuts herself into a hollow tree and the male feeds her and the chicks through a slit ([Wikipedia: Indian grey hornbill](https://en.wikipedia.org/wiki/Indian_grey_hornbill)). The bird here is larger than any living one and invented, painted in our own dots and dashes. No meaning is claimed for it, and it is not from a Gond story **[REVIEW]**.

One tree, 7,900 px high, climbed from its roots at night to its crown before morning.

| Part | What she does | New thought |
|---|---|---|
| The roots | the picture climbs the trunk and something circles up there. A chick has fallen. She lifts it into her basket | its wings bear them both for a moment: a second leap, borrowed (her own comes in Chapter 3) |
| The bark | up bracket fungi. Her shadow on the bark draws him: he crosses far off first, then close | leap over him, or wait |
| A way aside | boughs on the left that lead away from the tree | a feather for who looks the other way |
| The door | she stands where the shell is thin. He hears her. He breaks it open | bait him |
| The hollow | no way up. Two knocks, and his bill bursts through and sticks for 3.6 s | his bill is the step |
| The crown | out of the dark: the forest is a sea, and the lamps she lit burn in a line far below | |
| He sits before her | for one moment there is colour round his eye | he is not an enemy |
| The nest | the chick is home, and its wings with it | now without the second leap |
| The limb | he dives. Old wood behind her holds his bill, and she pulls three knots of grey briar out of him | the same trick, as a fight. Nobody dies, there is no health bar |
| The fall and the flight | the limb breaks. She falls past the whole tree, and he catches her. Then she leans and he flies, over the forest, at sunrise; the others come | |
| The waterfall | through it, and behind it is the river: Chapter 2 | |

140 flowers (91 of them in the sky), 4 feathers, 9 lights.

**Fairness.** Nine lights. He never begins a pass while she is in the air. First he is seen far away (1.25 s), then he comes (2.1 s). A blow of his wing takes a petal but does not throw her far. His bill trembles and creaks for 0.9 s before it comes free. What he has broken open stays open and is saved.

## Testing
`tests/nest.gd` plays all of it, root to waterfall: 45 checks. `-- --from=heart`, `--from=crown`, `--from=sky`, `--from=flight` start further up.
Not tested by people yet. Watch for: does a first-timer understand that his bill can be stood on? Is the flight too long?
