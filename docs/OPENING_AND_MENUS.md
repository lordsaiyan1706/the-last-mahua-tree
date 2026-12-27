# Opening and menus

## The opening (1 minute 44 seconds)
Played by the game itself, not a film file (`game/src/opening.gd`), and timed to music written for it.

| Seconds | Picture | Words |
|---|---|---|
| 0 | a village wall is painted before our eyes; its birds leave the wall | *In the villages at the forest's edge, every wall told a story.* / *And one old woman painted the best of them.* |
| 11 | the painted village at dawn: gathering, carrying, painting, children running | *Before the sun was up, the women went out for the Mahua's flowers.* / *The flowers were food, and sweetness, and seed for the next year.* |
| 32 | up into the crowns | *And deep in the forest stood the oldest Mahua of them all.* |
| 38 | the great tree in bloom | *Every spring, the old woman told its story. And every spring, she stopped before the end.* |
| 49 | it fades | *Then, one morning, it stopped.* |
| 56 | the colour runs out of the village, house by house; empty baskets under the tree | *The colour went out of the walls.* / *No flowers fell. The baskets stayed empty.* |
| 69 | night; families walk away; the lamps go out one by one | *One by one, the families left.* |
| 75 | she touches the grey wall, and goes toward the forest | *One girl walked the other way.* |
| 82 | the last petal flies over the whole first chapter, to her hand; the title; play begins | *The tree's last petal went looking for her.* |

Space, E or Esc skips it. The lines and the consequences shown are mine: **[REVIEW]**. What the village is based on: [VILLAGE_RESEARCH.md](VILLAGE_RESEARCH.md).

### The storyteller
A deep, slow voice speaks the lines above; the words stay on screen as subtitles. The two about the old woman are not recorded yet. Who he is, and the whole story: [STORY.md](STORY.md).
- Recorded with ElevenLabs (model `eleven_v4`, library voice "Vedant - Deep, Warm, Expressive"). A second reading, "Harish - Cinematic Narrator", is kept as a spare. Raw recordings: `art/voice/`.
- `python3 art/studio/voice.py vedant` (or `harish`) cuts the lines, slows them by 6 %, lowers them a semitone and adds a dark echo: `game/assets/sound/voice_0..9.ogg`.
- The music steps back by 11 dB while he speaks and comes back after. Skipping stops him at once.
- He is a boy from one of the families who left, grown old (Chapter 3 says so): not Baghdev, not a deity, not an ancestor. **[REVIEW]**
- **Licence: not cleared for sale.** Made on ElevenLabs' free plan, which allows no commercial use and asks for a credit to elevenlabs.io on anything published ([their help page](https://elevenlabs.io/docs/help-center/legal/can-i-publish-the-content-i-generate-on-the-platform), read 27 Dec 2026). Before the game, a demo or a trailer earns money, make the lines again on a paid plan (about 650 credits a reading) or use a real actor. The truest version would be a paid, credited Gond storyteller, perhaps also in Gondi.

## Title screen
Continue (when a journey exists), New journey (asks first if one exists), Chapters, Settings, Leave.
Both chapters are open to everyone while the game is in development.

## Pause (Esc, or Start on a gamepad)
Continue, Return to the last light, What the forest taught (everything she has learned), Restart chapter (asks first), Settings (sound, full screen, controls), Main menu.
The game also pauses by itself when another window comes in front.

## Saving
Each light saves. `user://journey.cfg` holds each chapter separately and which chapter comes next.

## Test
```bash
godot --headless --fixed-fps 60 --path game -s res://tests/menus.gd
```

## The title song: "By the Fire"
Second song, 27 Dec 2026. The first ("The Last Flower") had Gondi instruments on an invented tune; the lead said it did not feel right. This one is built from how the songs are made. `art/studio/theme.py`, 2 min 17 s, loops. Every instrument and voice is synthesised (`art/studio/strings.py`).

Studied: Roderic Knight's notes to *The Muria and Maria Gonds of Madhya Pradesh* ([Folkways FW 4028](https://folkways-media.si.edu/docs/folkways/artwork/FW04028.pdf), 1983).

| In the evening songs he recorded | In this song |
|---|---|
| slow, languid, barely metered | the guitar leans and hangs back |
| few notes in a narrow range, likened to 5-7-1-3-4-5 of a Dorian scale | the tune uses just those: A C D F G A |
| voices slide on the way down | guitar and voices do |
| three short equal phrases, A A' B, with a "hiccup", a rest, in the third | the same shape |
| two groups answer, overlapping | women on one side of the fire, men on the other |
| drums of six pulses, felt in twos or threes | mandar, one bar each way, with light jingles |

**Not taken:** any real melody or words; the opening word *relo*, which may call a totem tree, so the voices only hum; the flute music of the Anga; the bana.

**Know this [REVIEW]:** those recordings are of the Muria and Maria of Bastar. Your family's songs may be different. A recording from your own people, or a Gond singer, paid and credited, would be worth more than any of this.
