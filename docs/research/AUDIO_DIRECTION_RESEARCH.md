# Audio direction

No audio was generated. All numbers are from recordings of the automated player and from the game's own files. **Nobody, including me, has heard it**; listening models give measurements and rough tags, not taste.

## What is in the build (0.73)

From [SOUND_REGISTER.md](../SOUND_REGISTER.md): 511 files.

| Source | Files |
|---|---|
| ElevenLabs sound effects | 270 |
| Real recordings from India (animals) | 91 |
| ElevenLabs voice | 66 |
| ElevenLabs music | 31 |
| Cut from the lead's ElevenLabs songs | 22 |
| **Made by the project's own code** | **30** |
| Cut from another sound | 1 |

The 30 code-made: `cloth, far_2, forest, free, held, hop, insects, knock, leaves, lonely, memory, mist, morning, roar, rustle_0–2, sing, splash, step_0–4, stone_wakes, tap, twang, under, wake, wings`. Not every one is still triggered in the spare mix; check each before spending credits.

A synthetic-sound detector rated 13 of the 30 "likely synthesized", 16 "uncertain", 1 "real". It judges how a sound sounds, not its origin, so treat it as a hint.

## Measured mix

| Level | Loudness (LUFS) | Range (LU) | Peak (dBTP) |
|---|---|---|---|
| Chapter 3 | −14.4 | 8.6 | −0.8 |
| Chapter 2 (first 89 s) | −15.4 | 10.5 | −1.2 |
| Chapter 1 | −16.4 | 13.7 | −1.1 |
| Ridge | −17.4 | 9.8 | −1.1 |
| Chapter 4 | −17.6 | 23.4 | −0.6 |
| Water Stairs | −18.5 | 7.6 | −1.4 |
| Chapter 5 | −19.0 | 12.0 | −1.2 |
| Chapter 6 | −19.0 | 12.0 | −0.9 |
| Night Garden | −19.2 | 13.8 | −0.7 |
| Stepped Well | −20.0 | 11.6 | −1.2 |
| Lamp Road | −21.3 | 8.4 | −1.5 |

- **7 LU between levels.** A player who turns up the Lamp Road will be hit by Chapter 3. Aim all levels within about 2 LU (around −18), then keep deliberate quiet inside a level.
- Chapter 4 has a 59 s near-total stop at Baghdev. It is designed. Verify on speakers that it reads as held breath, not as a crash: one very low air or a single breath would settle it.
- Source files at or over full scale: `tap` (+1.8), `free` (+0.8), `roar` (+0.5), `wake`, `held`, `sing`. Late starts: `held` 501 ms, `memory` 468 ms, `wake` 158 ms, `sing` 138 ms. Fix these first; it costs nothing.

### Story scenes

| Scene | Loudness (LUFS) | Peak (dBTP) |
|---|---|---|
| Opening | −20.3 | −1.5 |
| Lamp Road to Chapter 4 | −19.1 to −21.8 | about −1.5 |
| Chapter 5 | −26.7 | −2.7 |
| Chapter 6 | −22.9 | −4.1 |
| Stepped Well | −23.2 | −1.5 |
| Ending | −20.8 | −1.5 |

The Water Stairs and Night Garden have no painted scene. Scenes sit 2 to 5 LU below most play, and Chapter 5's is about 6 LU below the other scenes: its voice may be hard to hear on a phone. Check it first. Each recording is the first minute of the level with its scene (the opening, about two minutes). The title screen's sound was not captured.

## What the benchmarks do

| Game | Practice | Source |
|---|---|---|
| Ori WotW | no percussion while exploring (her own sounds are the rhythm); combat music only when a fight gates progress; a puzzle room's music re-recorded faster at each rotation; boss themes foreshadowed; a cue muted because it was too sweet | [Coker interview](https://gamedeveloper.com/audio/in-depth-crafting-the-score-for-i-ori-and-the-will-of-the-wisps-i-) |
| GRIS | composer worked against builds; calmer in puzzle areas | [MCV](https://mcvuk.com/development/50-shades-of-gris-how-nomada-studio-created-a-game-that-evolves-visually-not-only-mechanically) |
| INSIDE | sound and play drive each other; a rhythm the player must obey | [GDC](https://gdcvault.com/play/1023731/A-Game-That-Listens-The) |
| Journey | score and levels shaped together around one arc | [GDC](https://gdcvault.com/play/1017700/Designing) |
| Little Nightmares | every sound has a job | [Lilja](https://www.thesoundarchitect.co.uk/littlenightmaresinterview/) |
| Planet of Lana, Neva | orchestral/vocal themes carry the companion bond | reading, not sourced |

## Our gap
The spare mix (one air, one voice, rests) is a mature choice. What it lacks is **response**. Music plays once, then 75–115 s of none, on a clock. In a level the automated player ends in two to six minutes, that is often one piece, unrelated to what she is doing.

## An identity of our own

Working rule: **wood, breath, bamboo, water, earth, and the women's and grandmother's voices. Nothing metal rings.** Keep the falling call A F D. Never call it Gondi music; say it is inspired by central India. Real Gond or Pardhan musicians, paid and credited, are the way to make it authentic.

1. **The knock is the signature.** Two quick, one after a breath: menu confirm, checkpoint, the petal, the last bud, the trailer's first and last sound.
2. **Layers that follow the puzzle.** For each main level, three stems of one piece: bed, then a pulse when the first part is solved, then the call when the way opens. Seconds of work for the player to hear cause and effect.
3. **Her body is the percussion.** Footsteps by surface, jump breath, cloth, landing weight, staff on wood, in the key where pitched.
4. **The forest comes back.** Each checkpoint adds one animal voice that stays. Silence at the start of a grey stretch then means something.
5. **Places have acoustics**: reverb and damping for the well, the hollow, the trunk; dry open air on the Ridge.
6. **Sound from where things are**: water, lamps, screens panned and faded by distance (already listed as not done for older levels in [LONGER_GAME.md](../LONGER_GAME.md)).

## Every group: keep, improve, replace, redesign, add

| Group | Verdict | Why |
|---|---|---|
| Real animal recordings | **Keep** | true to the region, a selling point |
| Grandmother's tune, the lead's songs, storyteller voice | **Keep** | identity; confirm commercial licence |
| Checkpoint, hand-on-surface sounds | **Keep** | already redesigned with taste |
| Music pieces (`score_*`, chapter pieces) | **Improve** | make stems that respond |
| Level-to-level loudness, clipped and late files | **Improve** | measurable faults |
| `step_0–4` (earth: long stretches of Ch3, Ch6 and the Stepped Well, part of Ch1) | **Replace** | the most repeated sound in the game |
| `forest, mist, morning, insects, leaves, lonely, under` | **Replace or delete** | code-made beds beside real air |
| `stone_wakes, wake, free, held, sing, memory, roar` | **Replace** | story moments deserve the best sounds; also the peak and timing faults |
| `hop, rustle_*, twang, wings, knock, tap, cloth, splash, far_2` | **Replace** if still triggered | most read as synthetic |
| Puzzle progress, wind screens, water level changes | **Redesign** | should say "closer" and "done" without looking |
| Surface-aware landing and climbing, per-place reverb, knock motif, stems, Watcher's own voice, title-screen theme | **Add** | |

## Order of work
Faults (peaks, late starts, loudness) → footsteps → story-moment sounds → stems in one level as a test → the rest. Then a listening session by you on headphones **and** a phone speaker, with notes per timestamp. Nothing above replaces that.
