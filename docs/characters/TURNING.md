# How she turns (0.57, 0.58)
Until now she was one side view. Turning, that picture grew thin, was mirrored and grew wide again. Now she turns through her other sides. She is flat paint in every one of them; there is no 3D model.

## What was there, and what was kept
- Her body is a puppet: painted parts on joints, moved by code (`game/src/puppet.gd`). Walk, run, jump, fall, landing, skid, climb, push, glide, swim, ride, reach, strike, rest and her feelings are poses of those joints. **All of them are kept as they were.** So are speeds, jumps and collisions (`traveller.gd`): turning is only seen, it delays nothing.
- **Reused:** arms, legs, staff, shawl ends and neck are round. One painting of each is right from every side.
- **Newly painted**, because no picture for them existed (`art/studio/angles.py`, the brushes and mixed colours of `heroine.py` and `wanderer.py`):

| Part | Sides |
|---|---|
| Head | every 15 degrees: 15 to 90 (to us), each with her eight faces; -15 to -90 (from behind) |
| Knot of hair | the same twelve |
| Body, skirt, shawl round the neck | 22, 45, 68, 90 and the same from behind |
| Basket | one, round, for every side that is not the side view |
| Foot | half and fully towards us, half and fully away |

The other side view, facing left, is the mirror of the right one, which is true of everything she wears: two straps, two hoops, the belt's end behind. What is not alike is the staff. It stays in her right hand, so facing left she holds it with the far one.

## How it works
1. The pose is made as if seen from the side.
2. Every joint is carried round her upright axis (`_seen_at`). A leg that swings towards us grows shorter, not thinner (`_laid`). What is nearer stands a little lower.
3. Each part that is not round shows the painting nearest to that angle (`_show_sides`), and what lies over what is set anew (`_arrange`).
4. **Between two paintings** the one that shows is bent the rest of the way (`shaders/round.gdshader`): what is near its middle moves most, its painted outline stays. So one passes into the next without a step.
5. **Head first.** Her head sets out, her shoulders follow, then her hips. At most 32 degrees lie between head and shoulders, and 22 between shoulders and hips. A turn takes about a fifth of a second at a run and in the air, half a second when she stands.
6. **Feet.** Standing, each foot stays where it was set down until it has to go: first the one on the side she turns to, then the other. The one that stands does not slide.
7. **The shawl** has a weight of its own (`_trail`). It leaves her neck where it still hangs, sweeps round behind the turn, swings a little past and settles. Facing us or away it falls down her back.
8. **The staff** stays in her right hand. While she turns through the front she lowers it: it goes round under her chin, not across her face, and is set down again on the other side. Turning to the forest it stands where it stood.
9. The knot, basket and hem swing on springs of their own, as before; the hem also swings with the turn.

## When
- **Turning about:** always through her face.
- **Standing at ease:** her shoulders turn half to us after a second; her face stays the painting from the side (0.78, see below).
- **In the story scenes** (`on_stage`, 0.65): from the side, and now and then up to half towards us. Never into the picture: until 0.64 she looked at the wall there, and nobody could see what she felt. The angle belongs to the feeling (`STAGE`).
- **Reaching** for something, and in wonder: her shoulders may go to it, her face stays in sight.
- **Bowed** (tired, afraid, cold) or reaching she holds the staff further off (`_reach_out`): it would stand before her face.
- **Up / down while standing still** (W, S; the stick): she turns to the forest, or to us. Nothing else happens.
- A scene can ask for it: `puppet.glance` in degrees, NAN for none.

`tests/motion.gd` measures it: the order of the paintings, how far any part moves in one frame, her size, how far the head leads and the shawl trails, her steps, the staff in her right hand.

## One face (0.78)
The lead, with a recording and a picture from play: "The girl face is inconsistent. Make the side profile earlier one as the base." At 15 and 30 degrees other paintings of her head were shown, with another skull, hairline and nose, and in the scenes she rested just there.
- **At rest her head is always the painting from the side**, in play and in scenes, in every mood. It moves by 6 degrees at most (`FACE_STAYS` in `puppet.gd`), which bends that painting and needs no other. Her expressions are all painted on it.
- The paintings at 15, 30 and -15 degrees are no longer used. Those from 45 on are seen for a moment when she turns about, and when the player looks up or down.
- Her open mouth was repainted smaller.
- Test: `game/tests/face.gd`.
