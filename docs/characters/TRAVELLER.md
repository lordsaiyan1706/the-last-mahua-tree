# The Traveller: design specification

> **She turns, 31 Dec 2026** ([TURNING.md](TURNING.md)): the same girl painted from before, behind and between. The staff no longer changes hands.
>
> **Fifth painting, 28 Dec 2026: the concept is in the game**, asked for by the lead. [The concept](HEROINE_CONCEPT.md)'s head, bun, tie and basket at half size; body, limbs, shawl and staff repainted with the same brushes (`heroine.py`, `wanderer.py`). Joints, movement and size are unchanged. All eight expressions are painted.


> **Fourth design, 28 Dec 2026: the girl of the app icon**, asked for by the lead. Big round head, short face, tall eye, high knot with a red tie and three loose locks, gold hoop, red dress with cut-paper marks, broad red shawl with cream stripes, basket on dark straps, striped wraps on her shins, round-knobbed staff. Painted in gouache (`art/studio/wanderer.py`). Joints and movement are unchanged. Older designs below are history.


> **Third design, 28 Dec 2026, asked for by the lead: a mix of the two.** Proportions, movement and the long shawl of the second; colours, patterns, ink line and the round, lit forms of the first. Painted in `art/studio/wanderer.py` with `kit.shape()`: light from the upper right, a warm edge, shadow turning to teal, the far arm and leg sunk back. The patterns are this game's own and carry no meaning **[REVIEW]**. The notes on the second design below are history.


> **Second design, 28 Dec 2026** (`art/studio/wanderer.py`). Everything below about her look describes the first one; her movement and rig are the same.
> - A girl of about twelve with real proportions: nearly six heads tall instead of three and a half, long legs, narrow frame.
> - Handloom cotton in ash, ochre and charcoal, barefoot. **One red thing: her shawl**, which is also what she glides on.
> - Silhouette: untidy knot of hair, trailing shawl, small back basket, a stick with a bend in it.
> - No ink line and no pale outline: only sunlight along the edge that faces it.
> - She breathes, and her head turns to what is near: danger first, then what shines, then what lives.
> - Her clothes are plain and belong to no named community. The strokes along her hem are this game's own **[REVIEW]**.


Version 2, 27 Dec 2026. Refines the approved original (`art/concepts/v1_approved/traveller.webp`).
These boards guide production. They are not sprite sheets.

![Original and refined](../../art/concepts/traveller/0_original_and_refined.webp)

## 1. What did not change
Bun-basket-scarf-staff silhouette; palette; hairline and swept hair; large kohl-lined eye; face profile;
tunic, sash, banded skirt, striped leggings, bare feet; triangle band on the basket; ringed staff head;
ivory outline on dark teal; head-to-body proportion and height (about 233 px on screen with bun and outline).

## 2. What changed, and why
Numbers match the board.

| # | Original | Refined | Why it is better |
|---|---|---|---|
| 1 | Staff head almost touched the nose | Staff moved forward, clear gap | Face and staff no longer merge at game size |
| 2 | Basket was a flat cup | Round open rim, dark inside, tapered body, larger weave | Reads as a real container; weave survives at distance |
| 3 | One strap crossing the chest, joined to nothing | A strap over each shoulder, under the arm, back to the base of the basket | The load could really be carried; it now has a believable pivot |
| 4 | A ringed circle at each knee; straight tube shins | One outline from knee to ankle, with a calf | Natural leg; no line crosses the joint when it bends |
| 5 | Three thin wires of loose hair | Two soft tapering locks | Looked like whiskers; now looks like hair and can swing |
| 6 | Red tie barely visible, bun low | Large tie, bun raised about 54 px in the drawing | A colour landmark from side, three-quarter and rear |
| 7 | Hem with six thin bands | Band, large dots, larger triangles, green edge | Fewer, bigger marks stay readable when small |
| 8 | Scarf like a plank | Narrow at the neck, full in the middle | Behaves and reads as cloth; built on bones |
| 9 | Many tiny sprigs | About half as many, larger, with open cloth between | Turned to noise at game size |
| 10 | Three thin bangles, two thin anklets | Two bold bangles, one anklet per foot | Thin lines flickered away |
| 11 | Far leg nearly as bright as the near one | Far limbs 42% toward teal | Two legs can always be told apart |
| 12 | Brow thin and fixed | Heavier single brow | It carries most of the expression |

Honest note: at the smallest size the two versions look alike. The gain is at full and half size, and above all in movement.

## 3. Turnaround
![Turnaround](../../art/concepts/traveller/1_turnaround.webp)

| Landmark | Height above sole (source px) | On screen |
|---|---|---|
| Crown | 1316 | 219 px |
| Eyes | 1115 | 186 |
| Chin | 929 | 155 |
| Shoulder | 852 | 142 |
| Waist | 612 | 102 |
| Hem | 372 | 62 |
| Knee | 260 | 43 |

She is 3.4 heads tall. She holds the staff in her right hand; the sash is tied on her right. Turning her
round in the game mirrors the picture, so the staff changes hands: a normal 2D convention, accepted here.

## 4. Construction
- **Basket:** rim 244 px wide, body tapering to the base, ornamental band in the middle third. Sits against the back; pivot at the shoulder. It may tilt up to 10 degrees.
- **Straps:** visible in front view as two verticals, in profile as one loop under the arm.
- **Staff:** 1100 px, taller than the shoulder, never crossing the face. Held at just over half its height.
  Planted when standing and walking; level at the hip when running; raised across the chest when jumping.
- **Clothes:** the skirt has two controls, *sway* (hem slides) and *lift* (back edge rises). Sash ends hang on her right.

## 5. Poses
![Poses](../../art/concepts/traveller/2_poses.webp)

| Pose | What must read |
|---|---|
| Stand | upright, attentive; staff planted |
| Walk | staff forward with the back leg; scarf low |
| Run | lean 17 degrees; long stride; staff level so **both legs stay visible**; scarf and hem trail |
| Jump | front knee high, back leg trailing; staff rising ahead; scarf falling behind |

## 6. Expressions
![Expressions](../../art/concepts/traveller/3_expressions.webp)

Only eyelid, gaze, brow and mouth move. Eight set faces; blends between them are allowed.

## 7. Silhouette and size
![Silhouette](../../art/concepts/traveller/4_silhouette_and_size.webp)

## 8. Joints
![Joints](../../art/concepts/traveller/5_joints.webp)

| Joint | Safe range from standing | Follows with delay |
|---|---|---|
| Thigh | 95 forward, 48 back | |
| Knee | 0 to 125 | |
| Ankle | -20 to 40 | |
| Shoulder | 120 forward, 62 back | |
| Elbow | 0 to 100 | |
| Spine | -5 to 22 | |
| Head | -22 to 12 | |
| Basket | -5 to 10 | short, heavy |
| Bun | -8 to 18 | short, springy |
| Scarf (4 to 5 bones) | free | long, light |
| Skirt sway, lift | -50 to 30 px, -15 to 70 px | medium |

Ranges in degrees. Parts of one leg share an ink line: all outlines are drawn first, then all fills.

## 9. Colour and pattern
![Colour](../../art/concepts/traveller/6_colour_and_pattern.webp)

Patterns are decoration drawn for this game. They carry no cultural or religious meaning and must not be given one.

## 10. Checklist for every new drawing of her
Bun, tie, basket, scarf and staff all present · nothing crosses the face · two legs visible when moving ·
light from the upper right · ivory outline round the whole figure, not each part · matches the landmark table.

## 11. In the game
Movement is built in `game/src/puppet.gd`; how it works is in [TECHNICAL_ARCHITECTURE.md](../TECHNICAL_ARCHITECTURE.md#5-how-the-traveller-is-animated).
Re-export after changing the drawings: `python3 art/studio/export_maiden.py`.

## 12. The cream dress (0.87)
By the lead's three reference sheets, 1 Jan 2027: **cream dress with rust stitching, a red belt, bare feet with a string of beads.** Her face, her red scarf and her staff stayed. Her bun and its red tie stayed as well: 0.87 gave her the long braid of the sheets, and the lead wanted the bun back (0.88). The basket and the red dress are gone from the game; where this page speaks of them it tells how she was until 0.86.
The app icon still shows the earlier girl: it is the lead's own picture. Painter: `maiden.py`, which takes the faces from `wanderer.py`. How the new body works: [MOVING.md](MOVING.md#her-body-087).
The sprigs on the scarf come from the lead's sheets. They are ornament without a stated meaning **[REVIEW]**.
