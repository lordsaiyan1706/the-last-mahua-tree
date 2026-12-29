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
