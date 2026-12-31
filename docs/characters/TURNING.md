# How she turns (0.57)
Until now she was one side view. Turning, that picture grew thin, was mirrored and grew wide again. Now she turns through her other sides. She is flat paint in every one of them; there is no 3D model.

## What was there, and what was kept
- Her body is a puppet: painted parts on joints, moved by code (`game/src/puppet.gd`). Walk, run, jump, fall, landing, skid, climb, push, glide, swim, ride, reach, strike, rest and her feelings are poses of those joints. **All of them are kept as they were.** So are speeds, jumps and collisions (`traveller.gd`): turning is only seen, it delays nothing.
- **Reused:** arms, legs, staff, shawl ends and neck are round. One painting of each is right from every side.
- **Newly painted**, because no picture for them existed (`art/studio/angles.py`, the brushes and mixed colours of `heroine.py` and `wanderer.py`):

| Part | Sides |
|---|---|
| Head | 30, 60, 90 (to us), each with her eight faces; -30, -60, -90 (from behind) |
| Knot of hair | the same six |
| Body, skirt, shawl round the neck | 45, 90, -45, -90 |
| Basket | one, round, for every side that is not the side view |
| Foot | towards us, away from us |

The other side view, facing left, is the mirror of the right one, which is true of everything she wears: two straps, two hoops, the belt's end behind. What is not alike is the staff. It stays in her right hand, so facing left she holds it with the far one.

## How it works
1. The pose is made as if seen from the side.
2. Every joint is carried round her upright axis (`_seen_at`). A leg that swings towards us grows shorter, not thinner (`_laid`). What is nearer stands a little lower.
3. Each part that is not round shows the painting nearest to that angle (`_show_sides`), and what lies over what is set anew (`_arrange`).
4. Head, chest and hips turn one after another, about 25 degrees apart. A turn takes a quarter of a second at a run and in the air, a little more when she stands. On the spot she sets one foot round after the other.
5. The knot, basket, hem and shawl swing on springs of their own, as before; the hem also swings with the turn.

## When
- **Turning about:** always through her face.
- **Standing at ease:** half turned to us after a second. Now and then she looks round, at us too.
- **Reaching** for something, and in the story scenes before the painted wall: half turned into the picture.
- **Up / down while standing still** (W, S; the stick): she turns to the forest, or to us. Nothing else happens.
- A scene can ask for it: `puppet.glance` in degrees, NAN for none.

`tests/motion.gd` measures it: the order of the paintings, how far any part moves in one frame, her size, the staff in her right hand.
