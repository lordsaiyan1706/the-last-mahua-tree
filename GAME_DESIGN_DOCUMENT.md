# Game Design Document — The Last Mahua Tree

Version 0.1 · Milestone 1 · Living document. Items marked **[REVIEW]** need the project
lead's decision before they are built, because they touch story or cultural meaning.

## 1. Pillars

1. **Movement that feels excellent.** Responsive, readable, forgiving (coyote time, jump buffering, corner slip). Leo's Fortune is the quality bar for *feel*, not a template for mechanics or look.
2. **A painted world you want to explore.** Every screen should read as Gond-inspired illustration translated into playable layers: patterned trees, dotted ground, animals woven into the scenery.
3. **Restoration, not conquest.** The Traveller repairs, listens and follows; no fighting. Challenge comes from traversal and understanding.
4. **Baghdev is a presence, not a mechanic.** The tiger appears with intent, is never hunted or fought, and is never a constant companion.
5. **Curiosity is rewarded.** Optional routes, hidden feathers, small stories told by the environment.

## 2. Premise

An ancient Mahua tree has stopped blooming. As its vitality fades, animals leave, waterways
are disturbed, old paths vanish, and the patterns painted on the world (on bark, rock and
water) begin to fade. A young Traveller sets out to find out why and to restore the balance.

This premise is **original fiction inspired by Gond visual traditions and forest life**. It is
not presented as an established Gond folktale.

### Themes
People and nature · respect for forests and wildlife · memory and storytelling ·
protection and responsibility · interdependence · cultural identity and belonging.

### Narrative delivery
No long cutscenes. Story is carried by: the state of the world (faded vs. restored patterns),
wildlife behaviour, short captions, the Storykeeper's brief lines, and a few authored camera
moments (landmarks, Baghdev, chapter endings).

## 3. Characters

| Character | Role | Status |
|---|---|---|
| **The Traveller** | Playable protagonist. Young, determined, observant. Carries a woven basket and a tall staff. | Design from the concept sheet; placeholder sprites in game. Name, age and gender presentation **[REVIEW]**. |
| **Baghdev** (tiger guardian) | Guardian of the forest's balance. Majestic, calm, intelligent. Appears at chosen moments: watches, leads toward hidden passages, reacts to restoration. **No combat, ever.** | Worshipped in the project lead's community. Only behaviours and imagery approved by the lead will be used. **[REVIEW]** everything beyond "respectful, non-combat presence". |
| **The Storykeeper** (owl) | Proposed original guide who remembers the forest's patterns. Gives hints and short lines. | **Original fictional character**; not claimed as Gond mythology. Personality and voice **[REVIEW]**. |
| **The Bamboo Guardian** | Proposed original character for Chapter 3 who maintains the bamboo bridges and mechanisms. | **Original fictional character.** Role **[REVIEW]**. |

### Baghdev design rules (proposed; for the lead's approval)
> **Decision (2026-12-17):** the project lead will write Baghdev's design and appearance rules
> personally. No tiger art, behaviour or cinematic work starts until those rules are in this
> document. The list below is only a starting placeholder and is replaced by the lead's rules.
- Never hunted, chased, attacked or used as a boss. No damage from or to the tiger.
- Never follows the player around. Each appearance is scripted with a purpose.
- Framing is respectful: the camera slows and widens; the Traveller stops and looks; music thins.
- The relationship develops: unseen presence (Ch1), tracks and glimpses (Ch2–3), recognition (Ch4), guidance (Ch5), return to its place (Ch6).
- No invented rituals, prayers, sacred stories or iconography. Any gesture by the Traveller toward Baghdev (e.g. bowing, an offering) is **[REVIEW]**.

## 4. Chapter structure

| # | Chapter | Environment | New mechanics | Story beat |
|---|---|---|---|---|
| 1 | The Fading Bloom | Dense forest, Mahua trees, settlement edge, streams, root bridges | Run, jump, climb vines, one-way branches, basic environmental puzzles | The great Mahua has not bloomed. Animals are leaving. Something watches from the trees. |
| 2 | The River's Memory | Rivers, waterfalls, caves, wetlands | Swimming, diving, currents, floating platforms, water-level puzzles | River and forest are one system; disturbed water is a symptom. |
| 3 | The Bamboo Realm | Bamboo forest, suspended bridges, valleys | Swinging, ropes, moving and collapsing platforms, mechanisms | The painted patterns are disappearing from the world. |
| 4 | The Spirit Woods | Moonlit giant trees, mist, glowing flowers | Light/shadow, hidden platforms, tracking, clue reading | **The Baghdev encounter:** respect and recognition, not combat. |
| 5 | The Lost Patterns | Caves, painted walls, old structures | Pattern restoration, symbol matching, mechanisms | The cause of the decline is revealed. **[REVIEW]: what the cause is.** |
| 6 | The Heart of the Mahua | The ancient tree, clearing, waterfalls, returning wildlife | All abilities combined, final restoration puzzle | The Mahua blooms; the forest returns; Baghdev returns to its place. |

**Open story question [REVIEW]:** what caused the decline? Options to discuss (we will not
choose without you): (a) a broken relationship, where people stopped caring for the forest
and its memory faded with them; (b) a natural cycle disrupted by a blocked river; (c) the
patterns themselves were taken or forgotten, with restoration meaning remembering. Each option
changes Chapters 2, 5 and 6.

## 5. Core mechanics

### 5.1 Movement (implemented, Milestone 1)
| Metric | Value | Notes |
|---|---|---|
| Max run speed | 7.0 u/s | ≈5 body-widths per second |
| Ground accel / decel / turn | 70 / 90 / 140 u/s² | Max speed in 0.1 s; stops in under 0.35 u |
| Full jump height | 2.6 u (+ up to ~10% apex hang) | ≈2 character heights |
| Tap jump height | 0.9 u | Release early to cut; continuous between tap and full |
| Time to apex | 0.40 s | Gravity derived: g = 2h/t² |
| Fall gravity | ×1.6 | Snappier descent |
| Coyote time / jump buffer | 0.10 s / 0.12 s | Forgiveness windows |
| Max fall speed | 18 u/s | |
| Climb speed | 3.6 u/s | Vines snap to centre; jump to let go |
| Swim speed | 4.2 u/s | Float at surface, dive with Down, jump out at surface |
| Character size | ~1.4 u tall, collider 0.5 × 1.28 u | |

All values live in `Assets/Settings/TravellerMovement.asset` and are covered by unit tests
(`MovementModelTests`).

### 5.2 Level-design metrics (derived from the above)
- **Standard gaps:** 2–4 u (comfortable at full speed). 4.5–5 u is the "skill gap" ceiling; use only for optional routes.
- **Step heights:** ≤ 1 u needs a tap; up to 2.5 u needs a held jump; > 2.6 u needs climbing or a platform.
- **One-way branches:** vertical spacing 2.0–2.2 u.
- **Ceilings:** ≥ 2.0 u of headroom above a jump take-off avoids bonks; corner slip forgives up to 0.18 u.
- **Teach, then test:** each mechanic first appears with no penalty for failure, then with a pit, then combined.

### 5.3 Interactions (first set implemented in Milestone 2, unverified in Editor)
Implemented: **levers** (tap Interact; one-way, so a puzzle can't be undone into a dead end),
**pressure plates** (held down by the Traveller or a block; momentary), **bamboo gates**
(slide open, never close on anyone), **pushable blocks** (push only, no pull; areas are
bounded by curbs so a block can always be pushed back), **pattern shrines** that grow
**root bridges**, and moving platforms that puzzles can start/stop.
Planned: water channels, following animal tracks, wildlife interactions.
Puzzles must show cause and effect on screen (camera zones frame the input and its target
together). No arbitrary guessing.

### 5.4 Pattern restoration (signature mechanic, Milestone 2+)
**First form implemented (M2):** hold Interact at a faded shrine; the vivid pattern fills in
while held and drains back if released; when complete it switches its targets on (Chapter 1:
a root bridge grows across a pit). The placeholder motif (dot rings, sun disc, two leaves) is
generic and must be replaced. **Later:** the Traveller restores patterns by
tracing or completing missing motifs (dot rows, leaf veins, animal outlines). Restored
patterns change the world: bridges of roots grow, water flows, animals return. **[REVIEW]:**
the motifs used must be approved, and ideally drawn by Gond artists, so we don't reduce Gond
art to generic "tribal patterns".

### 5.5 Collectibles
- **Mahua flowers:** on and near the main path; teach routes; count toward restoration (3–5 per area).
- **Feathers:** hidden, off the main route; reward exploration (planned: unlock Storykeeper stories / concept art).

### 5.6 Failure (implemented)
- Hearts (5). Hazards cost one heart with knockback and brief invulnerability.
- Pits and losing the last heart return the Traveller to the last checkpoint with a short fade. Hearts refill at checkpoints.
- **No game-over screen** (gentle, story-first). Progress is saved at every checkpoint.

## 6. Progression and saving (implemented core)
- Saved: scene, chapter, checkpoint, flowers, feathers, collected-item ids, unlocked abilities, completed puzzles, completed chapters, play time.
- Settings saved separately (volume, screen shake, fullscreen).
- Main menu: Continue (when a save exists), New Journey, Chapters (locked until Milestone 4), Settings, Quit.

## 7. Camera direction
Dead zone and look-ahead in the direction of travel; vertical re-framing only on landing
(no bobbing on jumps); faster tracking when falling; camera zones for vistas and landmarks;
subtle trauma-based shake (can be turned off in Settings).

## 8. Accessibility (baseline + plan)
Implemented: screen-shake toggle, full gamepad support, generous jump windows, no game over.
Planned (M6): remappable controls, hold-to-climb vs. toggle, subtitles for all lines, colour-blind-safe puzzle cues (shape + colour), reduced-motion option for parallax.

## 9. Audio direction
Atmospheric, organic, subtle, chapter-specific. **No sacred or community-specific music
without permission [REVIEW].** Planned systems: ambience beds, footsteps by surface, wildlife,
puzzle feedback, music layers.

## 11. Chapter 1: "The Fading Bloom" (Milestone 2 first pass)

Map: [`docs/levels/chapter01_layout.png`](docs/levels/chapter01_layout.png). About 270 units
long; target play time 8–12 minutes. Generated by `Chapter01Builder`.

| Section | x range | What happens | Teaches / tests |
|---|---|---|---|
| S1 Settlement edge | −16…34 | Huts in the background; caption; a grazing deer flees as the Traveller approaches; a harmless ditch, a tap-jump step, then the first real pit | Run, jump (no penalty first) |
| S2 Stream | 34…52 | Pool with a feather at the bottom; branches above for a dry route; birds scatter from a branch | Swim/dive or one-way branches |
| S3 Lever and gate | 52…92 | A bamboo gate blocks a tunnel; climb the vine to the lever on top of the root mass; the camera frames both | Climb; interact; cause and effect |
| S4 Pushable block | 86…112 | A 3.4 u ledge is too high; push the block against it and climb | Push |
| S5 Shrine | 112…150 | Restore the faded pattern; a root bridge grows across a 14 u pit; flowers float where the bridge will be | Signature mechanic |
| S6 Plate and gate | 146…188 | Standing on the plate opens a distant gate that shuts as soon as you step off; push the block onto the plate; a second deer flees | Combine push + plate |
| S7 Ravine | 188…202 | Ride the moving log; a feather on a high branch. **Reserved presence beat (disabled placeholder, [REVIEW])** | Timing |
| S8 The silent Mahua | 202…254 | The great tree stands bare; captions; chapter-complete card with flower/feather counts | Story beat |

Collectibles: 23 Mahua flowers, 3 feathers. Checkpoints: 5.

**[REVIEW] for the project lead**
- **Captions** are placeholder writing: "The Mahua should be in bloom by now.", "Not a single
  flower. Not even a bud.", "The great Mahua has not bloomed."
- **Settlement huts:** mud walls, thatched roof, painted plinth band. How a Gond settlement is
  shown (architecture, wall painting) needs your input.
- **Shrine motif:** generic placeholder, not a Gond motif.
- **Presence beat** ("something watches from the trees"): an empty, disabled `DesignNote` object
  at x ≈ 195. Nothing is shown until you write Baghdev's rules.
- **Botany:** the end tree is drawn bare (Mahua sheds leaves before flowering), so "bare, no
  blossom" reads as a missed bloom rather than a dead tree. Please confirm the image is right.

## 10. Milestone 1 test level (Movement Gym)
A linear test course that exercises every mechanic in order: run → steps → gaps (2/3/4) →
variable jump pillars (1/2/2.5) → one-way branches and drop-through → slopes (26°/45°) →
vine climb → pool (swim, dive, jump out) → moving logs and lift → ceiling corner →
thorns with a branch bypass → the Mahua tree (end). Four checkpoints, flowers and feathers along the way.
It is a tuning tool, not Chapter 1.
