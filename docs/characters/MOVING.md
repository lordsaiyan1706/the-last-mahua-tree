# How she moves

Aim: light enough to answer at once, heavy enough to belong to the ground. No force is switched on or off; each comes and goes along a curve.

| | |
|---|---|
| Starting | strongest from standing, easing as she reaches her stride (`_move`, 1.60 to 0.72 of `acceleration`) |
| Stopping | most of the speed at once, the last of it rolled out |
| In the air | she steers almost as on the ground (0.84); letting go, she keeps most of her speed (0.42 of the braking) |
| Top of a jump | gravity fades to 0.62 and comes back over 250 px/s, so the path is round. Height (261 px) and time in the air (0.78 s) are those of before: levels depend on them |
| Before a jump | two steps of the physics (0.034 s) in her knees |
| Second leap | the same pose as the first, upright. A forward roll was tried in 0.70 and turned down by the lead: it looked worse |
| Lying into her way | forward as she rises, upright over the top, a little back as she comes down |
| Corners | a corner up to 30 px over her head is slipped by; a rim up to 26 px above her feet is stepped over. Never against the way she wants to go |
| Fast screens | above 66 pictures a second she is drawn between two steps of the physics (`between`), and the camera with her |

**Camera** (`world.gd`): lead 170 px on a spring; 150 px down in a long fall, 90 px up in a great throw; after 3.5 s of standing it opens by 5 %.

Checked by `game/tests/flow.gd`. How she swings: [SWINGING.md](SWINGING.md). How she turns: [TURNING.md](TURNING.md).

## Her body (0.87)
Asked for by the lead with three reference sheets, 1 Jan 2027.

**Why she looked like a paper puppet.** Not the timing: feet, turns and springs were good and stayed. Upper arm, forearm, thigh and shin were stiff pictures on hinges; the back was one board; the dress only leant; the bun never moved; the scarf she glides with was one thick line; and the poses were timid.

| | Now |
|---|---|
| Arms, legs | each one picture, bent round elbow and knee (`_limb`). The flesh comes together inside the bend, the knee stands out |
| Back | bends and twists; shoulders turn against hips |
| Dress | its hem hangs on springs and lies over her knees |
| Scarf, belt ends | chains with weight (`strand.gd`) |
| Bun | on a spring: it nods after her (0.88; 0.87 had a braid, the lead wanted the bun back) |
| Elbow | bends one way only. In any change of pose it never takes the long way round |
| Run, jump, stop, strike, push | drawn anew: deeper lean, longer stride; a strike winds up, swings, arrives, swings out and comes back |

**The glide.** Her hands take the scarf up over her head, the front opens first and the wind runs down to the tail (0.42 s). Then it stands as a vault held in both fists: rounder when slow, long and low when fast. Each place on it is on a spring, firm at her hands and loose at the tail, so it lags when she steers. Landing, it comes down and is her scarf again (0.40 s).

**A blow that meets something** holds time for 0.065 to 0.085 s. The light along the staff is weak on purpose: the staff is what hits.

Push and pull keep their even speed (105 px/s), as the lead asked in 0.85.

Checked by `game/tests/girl.gd`: no skin stretched beyond 2, no gap at wrist or ankle, hands on the cloth, no jump of hand or cloth between two pictures, three weathers.
Cost here: 0.6 ms of the processor running and 0.9 ms gliding, against 0.2 and 0.3 ms before. Not measured on a phone.

## The run (0.89)

**Taken back in 0.90.** The lead: "old running was better". She runs again as in 0.88; the sprint is gone. What follows is kept as a record of what was tried.

**Dive (0.90).** Under the open scarf, leaning down: 660 px/s down, 26 % faster along. Letting go lifts her by 44 % of what she fell, at most 210 px. `traveller.gd`, `tests/dive.gd`.
By the lead's running sheet (eight pictures: contact, down, passing, up, flight, and the same on the other foot).

| | until 0.88 | now |
|---|---|---|
| Two steps take | 0.46 s | 0.53 s running, 0.59 s sprinting (the sheet: 0.5 to 0.67 s) |
| Stride | 196 px | 232 px, 290 px sprinting |
| Arms | the one with the staff hardly moved | both swing against the legs, bent at the elbow, a moment after the hips; her free hand is a fist |
| Body | rocks up and down on one plain wave | sinks as soon as the foot has her weight, rises through the push, long in the air |
| Leg behind her | folds at once | stays long after the push, then comes through |
| Lean | 25 degrees | 33, sprinting 42; her head gives it back and stays level |
| Bun, hem | follow her speed | and every sinking and rising of her body |
| Scarf on stopping | hangs in the air | catches up with her and comes down |

**Sprint:** after 1.1 s at a full run she finds a longer stride within a second: 490 px/s instead of 430. There is no button. Only on the ground: in the air she has the speed of her run again, so every leap is as long as before and no level changes. Not in water.

Paces are not switched: `_duty`, `_stance`, `_run_amount` and `_sprint` in `puppet.gd` all follow her real speed, and the ground she covers turns the cycle, so a foot that stands does not slide. Checked in the real game by `game/tests/stride.gd`. The shoulders may not turn further than 13 degrees: beyond that she would be painted from another side for a moment at every step.
