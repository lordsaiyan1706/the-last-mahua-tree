# Opening and menus

> The opening was changed on 28 Dec 2026 (the old woman and her empty corner; her brush lying still). The order and lines now: [STORY.md](STORY.md) and `game/src/opening.gd`. The times in the table below are from before.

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
**The lead's rule, 28 Dec 2026: use the first voice as it is, and do not alter it.** Its depth, mystery and whispers are the point. (My first treatment lowered it and added a dark echo, and it could not be made out; a clearer second voice, "Moksh", lost the mood.) Every line of the opening and the story scenes is spoken, and the words stay on screen. The whole story: [STORY.md](STORY.md).
- ElevenLabs, model `eleven_v4`, library voice "Vedant - Deep, Warm, Expressive". Recordings: `art/voice/`.
- `python3 art/studio/voice.py` only cuts the lines at their pauses and turns each recording up by one fixed amount. No filter, echo, speed, pitch or compressor.
- So that he is heard, the world gives way. **Since 0.74 the music does not stop for him** (see SOUND_OF_THE_CHAPTERS.md, "Under his voice"); until then: music, forest and effects step back by 21 dB from just before he speaks. Measured in a recording of the running game, he stands 8 to 26 dB above the rest. Skipping stops him at once.
- He is a boy from one of the families who left, grown old (Chapter 3 says so): not Baghdev, not a deity, not an ancestor. **[REVIEW]**
- **Licence:** every line in the game was made on the paid Starter plan. (Until 0.27 the opening and Chapter 3 used first takes from the free plan, which may not be sold.) The truest version would be a paid, credited Gond storyteller, perhaps also in Gondi.

## Title screen
Continue (when a journey exists), New journey (asks first if one exists), Chapters, Settings, Leave.
All eleven levels are open to everyone while the game is in development.

## Pause (Esc, or Start on a gamepad)
Continue, Return to the last light, What the forest taught (everything she has learned), Restart chapter (asks first), Settings (sound, graphics, help, controls), Main menu.
The game also pauses by itself when another window comes in front.

## Settings, Graphics
Pressing goes on to the next choice; left and right, or the small arrows, go both ways. Everything takes effect at once and is kept in `user://settings.cfg`. The choices stand in one place, `game/src/graphics.gd`.

| Choice | |
|---|---|
| Quality | low, medium, high, best. Sets the resolution, glow, mist and dust together; anything changed by hand makes it "my own" |
| Resolution | 540, 720, 900, 1080, 1440, 2160 rows of pixels, or as many as the screen has. What is seen never changes, only how finely it is drawn. A wide screen gets a wide picture |
| Screen, Window size | window, full without edges, full screen (F11 and Alt+Enter too). Not on phones, nor inside Godot's own window |
| Brightness | 80 to 140 %, for dark screens and daylight |
| Light and effects | glow, mist and rays, leaves and dust, shaking of the picture, lightning flashes |
| Frames | in step with the screen, at most 30 to 144 a second, show how many |
| As it suits this device | back to where it began: high on a computer, medium and 60 frames on a phone |

How it works: `game/src/screen.gd` tells the renderer to draw the game with fewer or more pixels and lays the result on the screen in one last step (`shaders/screen.gdshader`), smoothly and slightly crisper. At the screen's own resolution and 100 % brightness that step is left out. Fireflies are never thinned: in some places she needs them.

Measured here on a computer without a graphics card, Chapter 2: 427 ms a frame at 1080 rows, 221 at 720, 118 at 540. A real graphics card will differ.

## Saving
Each light saves. `user://journey.cfg` holds each chapter separately and which chapter comes next.

## Test
```bash
godot --headless --fixed-fps 60 --path game -s res://tests/menus.gd
godot --headless --fixed-fps 60 --path game -s res://tests/graphics.gd
```
With a real window (`xvfb-run`, without `--headless`) `graphics.gd` also checks pixels, window modes and the mouse.

## The songs
Chosen by the lead on 28 Dec 2026 in place of all earlier music. Made with ElevenLabs Music v2.5 (`art/music`), prepared by `art/studio/songs.py`: loops without a seam, quiet, their rumble held back. Asked for without guitar: two-headed hand drums, clay pot and log drums, iron scraper, ankle bells, jew's harp, buffalo horn, and humming voices that answer each other, over low strings. No words, no real melody, no flute of the Anga, no kingri or bana.

| Song | Where |
|---|---|
| Main theme | title screen; the opening from the day everything stops; story scenes; the last morning (Chapter 6) |
| Village dance | the good days in the opening; softly, when she sees the village as it was (Chapter 5, the Stepped Well) |
| The flood | the river ride (Chapter 2) and the deer's run (Chapter 3), under the water and the hooves |
| Night spirits | near a being of light; story scenes |

Walking through the forest has no music. Baghdev's scene is silent.

**Licence:** Starter plan: as read on 28 Dec 2026, [the terms](https://elevenlabs.io/music-terms) exclude "Studio Games" but not indie games under $500,000 revenue, and forbid Spotify and the like. Confirm before release. **[REVIEW]** The songs are AI music inspired by Gondi song, not Gondi music; a Gond musician, paid and credited, would be the real thing.

## An earlier title song: "By the Fire" (no longer used)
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

## The title screen since 0.24
The lead's picture, full screen: the girl sits against the roots of the Mahua and looks at one of its flowers. Lettering, ornament and brush stroke are cut from the picture and stand where they stood; the words of the menu are live, in the same letters. The stroke lies under whichever word is chosen, on every page of the title screen. Petals and dust come down through the light, which breathes slowly ("Leaves and dust in the air" in Graphics thins or stops them). On a narrower screen the right side of the picture is cut, never the girl or the title (`game/src/title.gd`).

## Gamepad and skipping since 0.26
Menus: stick or cross to choose, **A** to take, **B** to go back, Start for the pause menu; any gamepad, not only the first. Scenes are skipped by **holding** Space, A, E, Esc or a finger anywhere on the screen for 1.1 seconds; a ring in the corner fills meanwhile. A short press only shows how (`game/src/cinema.gd`, `controls.gd`). `tests/menus.gd` goes the whole way with gamepad buttons, `tests/touch.gd` with fingers.

## The chosen word (0.51, 31 Dec 2026)
Layout, lettering and the lead's gold stroke are as they were. What moves:

| | |
|---|---|
| The stroke | one stroke for the whole menu, which glides from word to word (nine tenths of the way in 0.14 s), a little thinner while it is quick, its end laid down anew. The choice itself is made at once: the paint only follows. Words are dark where the paint is |
| The light on it | one soft band of gold crosses it in three seconds and rests for two (`brush.gdshader`) |
| The sign | the lead's own, painted into the stroke. A Mahua flower in its place was tried in 0.51 and turned down |
| Another word | a fingertip on hollow wood (`menu_move`, three takes), softer when running over many |
| A word is taken | the pads of the fingers on a small wooden hand drum (`menu_choose`, three takes), and the paint warms for a moment |

Files: `game/src/menu_brush.gd`, `menu.gd`; sounds: `art/studio/menu_sounds.py` (ElevenLabs Sound Effects v3, about 11 credits). They are inspired by wood and hand drums in general and are not called the sound of any one people. The pause menu has the same sounds; it has no stroke, as before.

## The chapters (0.54, 31 Dec 2026)
A page of the menu like every other since 0.55 (its first version followed [the lead's picture](../art/reference/chapters_page.webp) with a thread, emblems and lines; the order was kept, the decoration turned down). Small gold words over each name; under a chapter, on a branch, the level that belongs to it. The names are the game's own (`Journey.told()`):

| Chapter | What belongs to it |
|---|---|
| I The Fading Bloom | The Lamp Road |
| II The River's Memory | The Water Stairs |
| III The Bamboo Realm | The Ridge of Winds |
| IV The Spirit Woods | The Night Garden |
| V The Lost Patterns | The Stepped Well |
| VI The Heart of the Mahua | |

- **Keys, gamepad:** up and down go through everything in the order of the journey, as before; a chapter opens as she comes to it. Left closes it, or goes from a level to its chapter; right opens. A begins.
- **Mouse, finger:** a closed chapter is opened first, an open one begins; the hook only opens and closes. Rows of levels are higher where fingers play.
- One stroke for everything: it lies under a chapter or, smaller and further in, under a level.

## One look for every menu (0.55, 31 Dec 2026)
The title screen is the parent of all menus. `game/src/menu.gd` holds the look, once; no menu sets its own.

| | |
|---|---|
| Heading | the name of the page, and under it the ornament that stands under the name of the game |
| Column | every word of every page begins at the same place, where "Continue" begins on the title screen |
| Letters | three sizes only: heading 54, what can be chosen 38 (a level of a chapter 31), what is only said 28 |
| Colours | cream; quieter for what is only said; gold only for small words that lead to others |
| What is chosen | the lead's stroke with its sign, gliding, with its slow light. In the pause menu too, which had only orange letters before |
| Ground | the same dark from the left, in play and on the title screen |
| Tables | controls, times and what the forest taught are in two columns |

A new page is a list of entries and gets all of this by itself. `tests/menus.gd` (`_one_look`) watches over it.
