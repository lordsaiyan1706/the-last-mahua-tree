# The living forest

> **28 Dec 2026:** the plants that sprang up behind her were removed at the lead's request: they cluttered the picture. Colour, sound, petals and birds still answer her.

The heart of the game: **the forest is fading, and she brings it back by moving.** Built 27 Dec 2026, after the lead found the game too easy and not surprising enough.

![First colour](../art/concepts/living_forest/first_colour.webp)

## What happens
| She | The forest |
|---|---|
| walks | colour returns around her, patterned plants spring up |
| takes her first flower | a wave of colour crosses the whole picture |
| stands where it is grey | hollow wind, and almost nothing else |
| brings colour back | birds, then insects and leaves: a koel, doves, a barbet, small birds near and far |
| keeps moving: runs, leaps, glides, gathers | her **flow** grows and the leaves stir with her |
| flows well | petals circle her, small birds fly beside her, she runs up to 8 % faster |
| stops, or is hurt | the leaves settle; nothing is taken from her |
| is chased by the Fade | it drains the colour behind her |

There is no meter on the screen. She sees and hears it.

**No tune follows her.** The first version played notes under her steps; the lead found it annoying and preferred the forest's own sounds, 27 Dec 2026. **There is no music anywhere in play**, not in chases, fights or the run across the sky (the lead's decision, 27 Dec 2026): "let the environment do the talking". Music is only on the title screen and in the opening. Every bell, chord and drum became something of the forest: a flame taking, a gust, wood groaning, hooves, wings, owls. The mix is in `_wish()` in `game/src/sound.gd`.

**One exception, asked for by the lead on 28 Dec 2026: a being of light brings slow music.** The song "Night spirits" fades in when one is near, the birds quieten, and it stays about 13 seconds after. Heard with: the creatures the songs call, the glowing fish of Chapter 2, the waiting deer of Chapter 3 until she rides, the deer of light in Chapter 4. Never in a chase or a fight. **Not with Baghdev**: his approved scene is silent **[REVIEW]**.

**Since 28 Dec 2026** the lead's songs also play, softly, on the two great rides, when the village is remembered and on the last morning ([OPENING_AND_MENUS.md](OPENING_AND_MENUS.md)). Walking stays without music.

**Pressing X** is heard: her sleeve and a small warm wooden note (three, in turn at random), then a low answering tone if her hand finds something, or a soft pat on moss if not. Not in Baghdev's scene. Test: `game/tests/spirits.gd`.

In Chapter 3 colour does not follow her, because there it returns when the Pale Moth is free. Plants and birds do.

## The songs: for those who want a challenge
A sleeping bud. Touch it and its seeds hang along a path through the air; take them all before their light goes out, and a creature of light crosses the forest. **Never needed to finish a chapter.** She can try as often as she likes.

| Song | Where | Seconds | The automated player had left | Creature |
|---|---|---|---|---|
| wind | Chapter 1, 2620 | 5.0 | 1.9 | bird |
| boughs | Chapter 1, 6085 | 4.8 | 1.7 | butterfly |
| chasm | Chapter 1, 17925 | 8.6 | 2.0 | deer |
| pool | Chapter 2, 1345 | 7.0 | 2.3 | fish |

The creatures are outlines of this game's own drawings, filled with rows of dots by `art/studio/bloom.py`. They and the plants are decoration and carry no stated cultural or religious meaning. The word "song" is mine **[REVIEW]**.

## Changing it
`game/src/bloom.gd` holds flow, colour, plants and birds; `game/src/song.gd` a song; `_songs()` in each chapter where they are.
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter1.tscn -- --songs
```
```bash
godot --headless --fixed-fps 60 --path game res://tests/chapter2.tscn -- --song
```
