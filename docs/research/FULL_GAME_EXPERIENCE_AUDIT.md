# Full game experience audit

Build audited: **0.73** (commit `25a1520`), 31 Dec 2026 to 1 Jan 2027 (UTC). Nothing in the game was changed.

Read this first, then [CHAPTER_BY_CHAPTER_ANALYSIS.md](CHAPTER_BY_CHAPTER_ANALYSIS.md) and [MASTER_TRANSFORMATION_ROADMAP.md](MASTER_TRANSFORMATION_ROADMAP.md).

## How it was inspected, and what that cannot tell you

| Done | How |
|---|---|
| Godot 4.7.2 launched on the latest build | Linux, no graphics card, no speakers |
| All 11 levels played | by the project's own automated players (`game/tests/`) |
| Pictures | a frame every few seconds, OpenGL renderer; the sheets are in [images/](images/) |
| Story scenes, title, pause menu, ending | captured the same way |
| Sound | recorded from the game's master bus while the automated player played |
| Sound analysis | meters (loudness, peaks, silence) and listening models (`earshot`) |

**Limits. Take these seriously.**
- **No human played it, and nobody heard it.** I cannot feel the controls, judge a puzzle's difficulty or hear the music. Anything about feel or beauty of sound is an inference.
- The automated player knows the answers. Its times are a floor, not a playing time.
- Stills, not video. Animation quality (weight, transitions, scarf) is judged weakly; it needs your eyes on a real screen.
- The shipped renderer is Vulkan (mobile). One side-by-side check showed Vulkan with slightly deeper contrast; darkness findings should be rechecked on your Mac.
- Chapter 2's audio recording stopped at 89 s (its check "laid her hand on the Mahua's root" fails in real-time headless recording, and passes in the normal test). The second half of Chapter 2 was seen but not heard.
- The title screen's sound was not captured.
- Settings sub-menus, touch controls, controller, Android, Mac and Windows were not exercised.

## The verdict in five lines

1. **The painted-wall story scenes are the most original and most sellable thing in the game.** Nothing in the benchmark set looks like them.
2. **The playable forest is handsome but generic**: a warm painterly side-scroller with one lighting recipe. It does not look like the walls.
3. **Readability is the biggest visual fault**: a red-orange girl on orange-lit ground, with every surface equally bright.
4. **Puzzles are a series of one-rule rooms.** Each idea is taught well and then put away.
5. **Nobody has tested it.** By the project's own notes, Chapters 2 (most), 3, 5, 6 and five of the added levels have never been completed by a person.

![Story scenes](images/scenes_a.jpg)

## What is strong

| Strength | Where |
|---|---|
| Wall-painting cinematics: dots, hatching, flat figures, the house as a canvas | opening, chapter scenes, ending |
| A restrained story with a secret told only by habits (the knock, the tune) | [STORY.md](../STORY.md) |
| Light that is also the mechanic | Lamp Road, Chapter 4, Night Garden |
| A memorable painted creature | the Watcher, Chapter 5 |
| A real change of place: open sky after roofs of leaves | Ridge of Winds |
| A payoff image | the Mahua blooming over the whole land, Chapter 6 |
| A camera already better than most indies | spring look-ahead, lean before gaps and enemies, opens when she stands, moves closer at story moments (`game/src/world.gd`) |
| Real animals of the region, credited | 91 recordings |
| Accessibility started | Gentle journey, patient hints, shake and particles switchable |

## What is weak, by area

### Environments and depth
- The same three or four trunks repeat at near-even spacing in most forest levels. One cannot tell x = 5,000 from x = 20,000.
- The ground is one nearly flat line. The lower third of the screen is dark rock fading to black, in almost every frame.
- Platforms are the same mossy disc, reused.
- Little lives in the foreground, so depth comes only from darkness behind.
- **Built things look like a different game**: the Water Stairs' and Stepped Well's tiled brick walls, bamboo plank platforms, the flat slabs of Chapter 6. They read as placeholder tiles beside the painted bark.

### Light and readability
- Ground, cliffs and roots are lit to the same saturation as the things that matter. The eye has no first place to go.
- The girl is about an eighth of the screen's height (large enough) but her red-orange sits on orange.
- Some stretches are close to black: Chapter 1's Fade (about 82 s and 102 s in the run), Chapter 2 near the Mahua's root, much of the Night Garden. Intentional darkness still needs one readable shape.
- The pale pattern birds, fish and deer float unlit and read as stickers laid on the picture.

### The Mahua
The tree is the title and the goal. At the end of Chapter 1 it is a small, thin tree with sparse orange leaves, about the height of a background trunk ([sheet](images/ch1_b.jpg), last two frames). In Chapter 6 it is magnificent. A player who quits in the demo never sees the magnificent one.

### Title screen, menus, cards
- **The title art shows another girl**: white skirt, sitting, a different painting style. The game's girl wears red and carries a staff. The first picture a buyer sees does not match the game.
- The title is calm and clear; the pause menu is clean but flat black over the world.
- HUD: "Mahua flowers 1 / 68" as text reads as a checklist in a game about noticing.

![Title](images/title.jpg)

### Opening
Headphone card, then about 113 s of story before the first input. The pictures are lovely; for a demo on Steam this is long. Hold-to-skip exists.

### Sound (detail in [AUDIO_DIRECTION_RESEARCH.md](AUDIO_DIRECTION_RESEARCH.md))
- Footsteps on plain earth, and the forest, mist, morning and insect beds, are still made by code.
- Chapter loudness differs by 7 LU (−14.4 to −21.3 LUFS).
- Music visits and leaves; it does not answer what the player does.

### Length
The automated player takes about **37 minutes** for the 11 levels, plus about 6 minutes of scenes. My estimate for a first-time person is **1.5 to 2.5 hours**. That is a guess until five people play it; the project's own goal is 3 to 4 hours.

## Endings, checkpoints, transitions
- Ending: the families return, the corner is painted, the teller is old, "And now you tell it." It is the best-written moment in the game ([sheet](images/ending.jpg)).
- Checkpoints have their own colour (turquoise) and sound. Good.
- Chapters are joined by a title card and a fade. Places do not visibly lead into one another, except Chapter 3 into the Ridge (bamboo at the left edge), which works and should be the pattern.
