# Baghdev: design specification

Version 2, 27 Dec 2026. Refines the approved original (`art/concepts/v1_approved/baghdev.webp`).
His **visual design** is approved. His first scene was agreed on 27 Dec 2026; its rules are in section 11. These boards guide production; they are not sprite sheets.

![Original and refined](../../art/concepts/baghdev/0_original_and_refined.webp)

## 1. What did not change
The head (same drawing, with adjustable eyelid, brow, ears and mouth corner); orange coat; stripe-and-dot pattern idea; pale muzzle and ruff;
amber eye; ear spots; low, level head; ringed tail; ivory outline; size beside the Traveller (shoulder 277 px on screen).

## 2. What changed, and why
Numbers match the board.

| # | Original | Refined | Why it is better |
|---|---|---|---|
| 1 | Shoulder drawn as an oval on top of the body | Shoulder blade under one continuous coat | It can slide up and forward as he walks, which is what makes a big cat look heavy |
| 2 | Thigh the same | Haunch melts into the back | One animal, not assembled pieces |
| 3 | Hind leg a post | Thigh, shank, raised heel and paw | The angled heel is what the eye reads as "cat" |
| 4 | Foreleg a post | Forearm, wrist and paw | Lets the paw fold when lifted and roll when it lands |
| 5 | Front legs overlapped | Far legs stepped apart and 44% toward teal | Four legs can always be counted |
| 6 | Belly grey | Warm pale belly | Grey looked ill |
| 7 | Eight rows of small marks round each stripe | Four rows, larger, then open coat | Stripes lead at a distance; pattern rewards a close look |
| 8 | Even tail | Thick root, slow S curve | Weight, and calm |
| 9 | High round paws | Flat, broad paws | Better contact with the ground |
| 10 | Visible seam at the neck | Neck flows into the shoulder | The head can lower and turn without a line opening |

## 3. Turnaround
![Turnaround](../../art/concepts/baghdev/1_turnaround.webp)

| Landmark | Height above sole (source px) |
|---|---|
| Ear tip | 992 |
| Shoulder | 928 |
| Eyes | 774 |
| Chin | 524 |
| Belly | 430 |
| Wrist | 202 |

Front and three-quarter faces are drawn from the same markings as the profile: two brow patches, cheek patch below the eye, white muzzle and ruff.

## 4. Movement
![Poses](../../art/concepts/baghdev/2_poses.webp)

- **Shoulder:** turns *and* slides. In the walk the near blade rises 14 px as the paw reaches; the far one drops 6.
- **Legs:** one pair wide apart while the other passes. Heel stays raised; only the paw touches the ground.
- **Tail:** six bones. Starts a beat after the hips and never whips. Tip up slightly, never straight up.
- **Head:** stays level while the body moves under it. This is the main source of his calm.
- **Pace:** slow. Long stride is for distance, not for chasing anyone.

## 5. Expressions
![Expressions](../../art/concepts/baghdev/3_expressions.webp)

Seven, all small. Mouth closed in every one: no snarl or roar is designed. Order of change: ears, then eye, then head.

## 6. Silhouette and size
![Silhouette](../../art/concepts/baghdev/4_silhouette_and_size.webp)

## 7. Joints
![Joints](../../art/concepts/baghdev/5_joints.webp)

| Joint | Safe range from standing (degrees) |
|---|---|
| Shoulder | 56 forward, 32 back, slide up to 18 px |
| Elbow | -20 to 70 |
| Wrist | -10 to 45 |
| Thigh | 56 forward, 45 back |
| Knee | -20 to 62 |
| Heel | -55 to 20 |
| Paw | -20 to 40 |
| Neck, head | -4 to 14 each |
| Ears | -7 to 30 |

Tried in still poses only. Body, neck, near shoulder and near legs share one ink line; muscle parts fade into what lies beneath.

## 8. Colour and pattern
![Colour](../../art/concepts/baghdev/6_colour_and_pattern.webp)

The marks are decoration drawn for this game and carry no stated meaning. The ear spots are a natural tiger marking.

## 9. Not to be added without the project lead
Halo or ring of light, ornaments, garlands, marks on the forehead, offerings, attendants, any gesture that suggests a ritual.

## 10. Checklist for every new drawing of him
Four legs countable · heel raised · shoulder above the spine line only when that leg reaches · mouth closed ·
stripes readable at half size · light from the upper right · ivory outline round the whole figure.

## 11. In the game: rules of his first scene
Proposed to the project lead and approved with "Build Baghdev's scene", 27 Dec 2026. It is a scene for this game, **not a Gond tradition**.

| Rule | In the scene (`game/src/baghdev.gd`, end of `chapter4.gd`) |
|---|---|
| He is simply there | when she has let her light go, every sound stops, and he stands between the trees. No leap, no roar |
| Stillness lets him stay | if she is still for about three seconds he looks at her, closes his eyes once, turns, and walks |
| Rushing makes him gone | run at him or come too near and he is not there. Be still, and he is there again, further on |
| Never fought | her staff stays down; no key does anything to him; he has no health and cannot hurt her |
| He guards by being there | the loose dark keeps away while he is near |
| He leaves without explanation | he passes behind the last trees. Beyond them is the morning |

**His second scene, asked for by the lead on 29 Dec 2026** (`game/src/morning.gd`, end of Chapter 6): after the Mahua blooms he comes, sees it and leaves. The same rules: no sound, no music, no light of his own, and she stays where she is.

**Questions you did not answer, so I took the most restrained choice. Correct any of them:**

| Question | Chosen |
|---|---|
| May she come near or touch him? | never nearer than about two of his own lengths; no touch |
| Should she show respect in some way? | nothing is shown or asked: only stillness. I did not invent a gesture |
| May he make a sound? | none, not even footsteps |
| May he have light, ornament or offerings? | none (section 9 still holds) |

His movement comes from the approved drawing: `art/studio/baghdev_moves.py` turns only the joints. Order of paws, planted feet, sliding shoulder and level head follow section 4. The mouth is always closed.
