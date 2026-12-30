# Cinematic work: the log

What was done from [CINEMATIC_RESEARCH.md](CINEMATIC_RESEARCH.md), in order, with what was measured and what nobody has tried yet.
The research was written before The Lamp Road, The Ridge of Winds and the volume settings existed; where it describes something that has changed, the log says so.

## Phase 0: the sound must not fall over (29 Dec 2026)

| Asked for | Done | How it was checked |
|---|---|---|
| Find the mixer crash, take back only the sound part of `e06ea2c` | `game/src/sound.gd`: a channel with a tap for every bed and for the scene music. The painted loading walls stayed out | `tests/sound_storm.gd`: old code crashed in 6 of 8 runs (each 40 game minutes, about 144,000 sounds), new code in 0 of 11 |
| Separate buses | Music, Forest, Effects, Voice. All but the voice step back while the storyteller speaks | `tests/sound.gd`, 19 checks |
| Own volume for each | Settings, Sound: four entries, 0 to 10, by touch, keys or controller; kept in the settings file | `tests/sound.gd`, `tests/menus.gd` |
| Limits on overlap | At most 3 steps, 3 wingbeats, 4 tings at once; a detail never cuts off something that matters; no take twice running | `tests/sound.gd` |
| Sounds with a place, without Godot's own 2D player (its panning meets the same fault) | `Sound.play_at`, `Sound.thing`: eight channels for lasting sounds, six for short ones; side, distance and dullness follow the picture | `tests/sound.gd` |
| Rooms | One reverb for the effects, blended by place (`Sound.room`). One, not two: nowhere in the game do two rooms sound at once | `tests/sound.gd` |
| Listening audit | [SOUND_REGISTER.md](SOUND_REGISTER.md), made by `art/studio/sound_audit.py`: length, loudness, peak, seams. **Measured, not heard.** | many of our own early sounds touch the limit; the limiter on the way out holds them |
| Licences | Everything made with ElevenLabs in the game comes from the paid plan. Open: where the title picture came from | [ASSET_REGISTER.md](ASSET_REGISTER.md) |
| Switch for the shaking picture | Was already there (Graphics, Light and effects) | |

Found on the way: "Leaves and dust in the air" had no effect on the title screen. It has now.

## The shared systems (29 Dec 2026)

One script, `game/src/place.gd`, belongs to every level. A chapter only fills in lists; empty lists change nothing, so the other levels play as they did.

| System | How | Who uses it now |
|---|---|---|
| Ground underfoot | Bodies called Bough, Log, Bridge, Lift are wood, stones are stone, `metadata/surface` says otherwise, `surfaces` names the open ground. Steps, landings and dust follow | Chapter 1: moss, leaves, earth, wood, stone |
| Air of a place, layers, details | `zones`: beds, walls (reverb), single sounds that come from somewhere, never closer than 2.4 s apart | Chapter 1, five zones |
| Wind | One gust crosses the picture; leaves, grass, dust in the air and the sound of the air follow the same front | Chapter 1 |
| Framing | `frames` compose stretches of the road, `arrivals` open the picture once, `glance` leans towards something. None takes the controls | Chapter 1: 4 frames, 3 arrivals |
| Silence | `hush(to, seconds)` | Chapter 1 |
| Animals | `gentle.gd`: langur, peafowl, deer, small birds have a voice when first met, and start when she lands hard close by. `flock.gd`: birds that flee | Chapter 1 (`wild`) |
| Light that goes out | `dim_pool` in `world.gd` | Chapter 1 |

Not made: a separate "beat controller". The held moments keep `_moment` and `_moment_over`, which every chapter already uses; the free ones are `glance`, `hush` and `gust`, which is all a beat needed.
In all chapters, birds, deer hooves and wings now come from where they are.

## Chapter 1, the pilot (29 Dec 2026)

**Picture**
- The earth is painted as far down as the camera looks; the black pillars and slabs are gone.
- The foreground has its own shapes: leaves over the golden wood, bare twigs and dead grass in the grove, hanging roots under the vault (`art/studio/front.py`).
- Figures on near trunks are quieter while the forest is faded and brighten with it.
- A trunk whose foot was cut off flat at a ledge now stands on it.

**The six moments** (she keeps her freedom in the first four)
1. *First silence*, x 7900: birds leave, every sound goes, the sun goes out of the grove, for about eight seconds. Some of the cold stays until a light holds the Fade back.
2. *The Fade comes*, x 9270: all sound drains, birds burst past her from behind, then it is there, heard from the side where it is.
3. *The vault*: walls to hear, drips from different places, the picture opens; both lamps lit, the gate sinks and lets light in.
4. *The scarf over the gully*: once, the cloth fills, a gust comes, the picture opens.
5. *The Mahua*: seen from x 19900 already; when she touches it, colour, gold light, flowers of memory and one held tone come and go together.
6. *The petal*: near silence, then one petal comes down to her hand. Nothing is said.

**Sound:** 25 prompts, 60 takes, 38 recordings kept, about 670 credits. Prompts, model, date, plan: `art/sfx/prompts.json`; cutting: `art/studio/sfx_forest.py`. Two cues are our own (`stone_wakes`, `tree_remembers`). "Wake" is no longer heard in Chapter 1. Takes that fell into the rhythm of the brush were thrown away.

**Measured** (software renderer, one machine; says nothing about a phone or a Mac): 2 to 6 % more time per frame than 0.28, close to the noise of the measurement; pictures in memory 299 → 328 MB. `tests/cost.gd`.
The mix, from film: the forest −21 to −30 dB, the petal scene down to about −60 and then −44.

**Tests:** `tests/place.gd` (18 checks) and every older suite, 20 groups, no failures.

**Left out, and why**
- *Falling Mahua flowers along the road:* only at the tree, and only as memory. A road full of petals would hide the one petal that matters.
- *Stone footsteps in the vault:* its floor is painted as earth and roots, so it sounds like that. Only the stone itself sounds of stone.
- *Her breath after running:* it would be a voice for her, which she has never had. To be decided by the lead.
- *Lights that cast light:* the research itself advises against them.

**Not known:** nobody has heard any of this. It was chosen by measurement and by looking at pictures of the sound. No phone, Mac or Windows PC has been measured.

## After the lead had heard it (0.30, 29 Dec 2026)

"Sound clutter, mix it well", "give people time to breathe", "an option to stop music altogether", a word about headphones. Everything else "feels good" and was not touched. Chapter 1 only.

**Why it was cluttered:** the new air had been laid over the old synthetic layers instead of replacing them. On the same walk 4 to 8 layers sounded at once.

| | 0.29 | 0.30 |
|---|---|---|
| Layers at once, on average (seven stretches of the chapter) | 4.0 to 8.1 | 1.0 to 2.5 |
| The wood while she stands | -25 dB | -33 dB |
| Her steps above the forest | 4 dB | 12 dB |

**The rules now** (`spare` in `place.gd`)
- One air for one place. The old layers do not play here.
- One voice at a time: bird, twig, animal or drip, and five to seven seconds before the next.
- What matters makes the forest step back 8 dB (the scarf, the stones, the gate, the tree).
- No second sound on top of a first: a flower is only picked, a light only lit.

**Room to breathe**
- The forest rests by itself: about half a minute to a minute of life, then some thirteen seconds of nearly nothing.
- When she stands still for a while it grows quiet and the picture slowly opens. When she walks it comes back.
- After the scarf's words, and after the Fade is held back, nothing sounds for eight to nine seconds.

**Music:** "Music: on / off" stands on the first page of Settings. Off means none: not at the title, not in the scenes, not in the chase, no single notes in the mist; the air carries the scenes instead. The storyteller stays.

**Headphones:** before the opening, `headphones.gd`: black, 1.4 s in, 3 s, 1.3 s out, black; the scene opens out of the same black. A press ends it early. "Hold to skip" now waits for the first picture.

Tests: `tests/opening.gd` (12), `tests/place.gd` (22). It found that a long rest would have kept the forest quiet for long after she walked on; corrected.

## All other levels (0.31, 29 Dec 2026)

The lead: "the mix is clean now", "make changes to other levels now". The full mix of 0.29 is written down in [SOUND_MIX_FULL.md](SOUND_MIX_FULL.md).

**The mix.** Ten levels, 46 places, `tests/mix.gd`: 5.2 layers at once on average before, 1.4 now; at most 3. Every level has its own air, ground underfoot, rests and arrivals (`_set_the_place` in each).

| Level | Air | What is new to hear | Moment |
|---|---|---|---|
| The Lamp Road | night, soft crickets, a far owl | the stream from its nearest point | the picture opens at the pit and the stream |
| 2 The River's Memory | bank, gorge, painted well, grey lake, rapids | falls and banks where they are; steps in shallow water; lotus | the old fish calls once in the dark; nothing at all, then the river; the still water in silence |
| The Water Stairs | morning wood | the one water is heard from the pool it is in, and where it pours | a silence before she lets it go |
| 3 The Bamboo Realm | wind in bamboo, then rain | canes that touch; thunder near and far, the rain steps back for it | over the gorge no hooves; after the moth birds join cane by cane |
| The Ridge of Winds | its one wind | dry grass underfoot | none new |
| 4 The Spirit Woods | night, hollow, high star wind | moonflowers turn, the light goes on from flower to flower | the sky road with only wind |
| The Night Garden | night, then hardly anything | the bowl that keeps her light can be heard softly | silence before the garden opens |
| 5 The Lost Patterns | wind through broken walls | remembering turns it into the village at work, and the ground into swept earth; the Watcher's joints from where its legs are | the first memory opens the picture; the brush is heard on the wall again |
| The Stepped Well | wind, cave, height | an echo that grows with depth; how high the water stands | silence before the water returns |
| 6 The Heart of the Mahua | hollow wood, high air, morning | creaks far up in the trunk; the grey from below | silence, then the heart; her hum nearly alone; birds one kind after another |

**Baghdev.** Nothing was added. Two old faults were found and corrected: a sound from before his scene still rang as he appeared (he now comes two seconds later, after it has ended), and far-away boughs of light rustled into his silence. `tests/moments.gd` listens for fourteen seconds: no bed, no single sound.

**Picture.** The earth is painted down to where the camera stops in all nine levels that had flat dark fills. The memory wall (Chapter 5, the well) is an old wall now: fallen plaster, cracks, rain, and faint ghosts of the four paintings that come back. The heart has volume. Clouds in dry brush over the crown, blue at night, gold at dawn. Foregrounds: hanging shoots at the river, near canes in the bamboo, bare twigs in the night.

**Sound made:** 21 prompts, 46 takes, 25 recordings kept, about 900 credits. One lotus take was thrown away because it fell into the rhythm of the brush; "breathing of the trunk" came out as loud creaks and is used as single creaks.

**Measured** (software renderer, one machine): time per frame unchanged within the noise; pictures in memory 18 to 50 MB more per level (most: Chapter 5, 283 to 333; highest: Chapter 2, 398).

**Tests:** 24 groups, no failures, among them the clumsy players of The Lamp Road and the Ridge.

**Not done, and why**
- *Dawn music in the bamboo, a hum in Chapter 5; kingfisher, lily pads, rain splashes, soft edges on shades, moths:* done in 0.32, below.
- *Pitch for each pool of the Water Stairs:* its place is heard instead; a pitch would have been a note.
- *Real 2D lights:* as before.

**Not known:** no person has played or heard these levels in this version.

## 0.32, 29 Dec 2026: music in four places, and small lives
The lead asked for more music "only where necessary", in the same vibe, and for more animation.

**Music.** (Until 0.47; since then see [SOUND_OF_THE_CHAPTERS.md](SOUND_OF_THE_CHAPTERS.md).) Walking stays without music. It was judged necessary in four places:
| Where | What | From |
|---|---|---|
| The flights: Chapter 1, Chapter 5, and now the climb out of the grey in Chapter 6 | `chase`: barrel drums, clay pots, ankle bells, a loop of 46 s | new, replaces our own synthetic loop |
| The two duels: the Choked Root, the Pale Moth | `battle`: slow heavy six, low strings, a loop of 38 s | new, replaces our own synthetic loop |
| What comes back: light in the bamboo, water on the stairs | `returns`, 15 s | cut from the title song |
| The painted wall remembers: Chapter 5, the Stepped Well | `wall`, 24 s: an old woman hums, then a girl with her | new |

The drums are 2 to 4 dB quieter than the loops they replace. "Music: off" silences all four. No take holds the brush's knock as a figure standing alone (measured). The two takes made for `returns` came out as bare humming, too near to the grandmother's own, and were not used. The old loops can be made again: `chase()` and `battle()` in `sound.py`, no longer in its list so that they do not overwrite these. "Gondi" here means instruments and colour described to a machine; it is **not** authentic Gond music, and nobody should call it that.

**Small lives** (`game/src/life.gd`): butterflies by day that settle and leave when she is close, and shelter from the storm; night moths round the lamp, the burning posts, her own light; dragonflies, a diving kingfisher and leaping fish over living water; far birds crossing; lily leaves that rock when a ring or she herself reaches them; rain that bursts where it lands. They keep near the camera, are gone while Baghdev is there, and go out with "small particles: none".

**Things that already were there move more:** shades trail smoky edges behind their speed; dust rises when she remembers and falls when she lets go; the grass feels the staff and the bloom; a turtle breathes out bubbles' rings before it dives; light runs along the woken veins to the heart and the walls inside the tree breathe with the roots; birds leave the crown in the last dawn.

**Corrected:** a root arch in Chapter 6 ended in a flat cut over a pit.
**Tried and taken out:** hearth smoke in the past. The houses there are still painted as ruins, so smoke made no sense.

**Measured:** frame time the same as 0.31 on the same machine (Chapter 2 278 against 288 ms, Chapter 3 176 against 181, software renderer). **Tests:** 25 groups, no failures; new: `tests/life.gd`.
**Not known:** nobody has heard this music in the game or played this version; the takes were chosen by measurement, not by ear.

## 0.32.1: the sun's rays on the Ridge
Found by the lead on the phone: the rays lay on a sheet over the whole picture, so they shone across earth, leaves and her, also where a cliff stood before the sun. They now lie over the far land and behind everything near, and go out when land hides the sun (`ridge.gd`, `_sun_rays`).
