# The sound of Chapter 1 (0.43)

Asked for by the lead on 30 Dec 2026 as the standard for the whole game. It replaces the older rule "no music while walking". Since 0.47 the other levels have it too: [SOUND_OF_THE_CHAPTERS.md](SOUND_OF_THE_CHAPTERS.md).

*The forest is alive, something is quietly changing, and the Mahua holds a forgotten memory.*

## 1. The music: one call, three pieces

One falling call holds it together. It is heard in parts, and whole only at the end.

| Piece | File | What it is | The call |
|---|---|---|---|
| The wood | `score_wood`, 88 s | flute over a warm bowed drone, plucked folk lute | A F D |
| The deep | `score_deep`, 90 s | the same flute, emptier, long pauses | G D; twice A F D far behind her |
| The Mahua | `score_tree`, 96 s | the flute alone, then low strings | A F D, and A G F D |
| The petal | `score_petal`, 10 s | cut from the Mahua's piece | **A G F D, whole** |
| Something found | `found`, 9 s | cut from the wood's piece, as if from far off | A F D |

**The voices.** Two women, wordless, a long "oo", very soft and as if far off, sing A G F: the call without its last note. The flute brings it home to D. They are in all three pieces (`art/music/voices.mp3`, a separate recording laid in). They do not hum: the hum belongs to the old woman ([STORY.md](STORY.md)).

All in D, on the notes D F G A C, which the title song also uses. The second and third were generated with the first as their reference. Made with ElevenLabs Music v2.5. Say "inspired by the folk music of central India", never "Gondi music": no Gond musician has played on it. A real one would be better ([ART_BIBLE.md](ART_BIBLE.md)).

**Where**

| Road (x) | Music |
|---|---|
| Opening scene | its own, as before |
| Behind the leaves (below -40) | none of these; the deer has its own texture |
| -40 to 7500, golden wood and high boughs | the wood, after 5 s of peace |
| 7500 to 7900, first silence | none |
| 7900 to 9250, the grove; 22500 to 26900, roots and chasm | the deep |
| The chase of the Fade | none of these; its own |
| from 27750, before the Mahua | 6.5 s of nothing, then the Mahua's piece, once |
| Her hand on the bark | it steps aside for `tree_remembers` |
| The petal | the petal's phrase; its last note comes as the petal reaches her |

A piece plays once, fades in over 6 s, and is followed by 70 to 110 s without music. It steps back, and comes again without beginning anew, when a being of light or the deer is near, when the forest falls silent, and in scenes. "Music: off" silences all of it.

## 2. The air

| Road | Bed | Character |
|---|---|---|
| golden wood | `wood_air`, `wood_insects` | warm, close, welcoming |
| gully | more wind, fewer insects | open |
| high boughs | leaves nearer, insects below | among the leaves |
| grove and after | `air_pale`, a trace of leaves | dry; the insects have stopped |
| roots, chasm | `air_cave`, `air_chasm` with their rooms | as before |
| towards the Mahua | everything thins to 30 % | plus `tree_low`, a soft hum around 100 to 400 Hz that phones can play, and a tired creak now and then |

`wood_air` is 54 s long before it comes round (the old bed was 20 s, with the same few birds every time). Never more than two layers of air at once.

## 3. The animals

Real recordings from India, confirmed species, all found in central Indian forest: [CREDITS.md](CREDITS.md). Only the woodpecker's drumming is made (ElevenLabs), because no clean free recording was found.

| Kind | Heard between (x) | Where it sits |
|---|---|---|
| Oriental magpie-robin | start to 6900 | middle branches; the first singer |
| Red-vented bulbul | 100 to 7300 | near, often answered |
| Common tailorbird | 300 to 4200 | low bushes |
| Palm squirrel | 500 to 5600 | trunks |
| Indian peafowl | 800 to 26300 | far, on the ground |
| Coppersmith barbet | 900 to 6300 | far crown |
| Spotted dove | 1200 to 27100 | the last that is left |
| Black-rumped flameback, and drumming | 1500 to 7100, 8300 | trunks |
| Indian golden oriole | 2300 to 6700 | crown, answered |
| Asian koel | 2600 to 7600 | far |
| Common hawk-cuckoo | 3400 to 8000 | far |
| Greater racket-tailed drongo, rufous treepie | 4300 to 7200, 7500 | high boughs |
| White-rumped shama | 4600 to 7000 | deep shade |
| Indian cuckoo | 4900 to 26800 | very far, four notes |

- One speaks at a time. Then a pause that is never the same: 3 to 8 s in the golden wood, 20 to 36 s in the grove, 40 to 60 s before the tree.
- Never the same kind twice running, nor the same recording. Some are answered by another of their kind, farther off.
- Each kind has fixed perches, so a bird is ahead, passes, and stays behind. Farther means softer, darker, and more echo.
- They go silent one kind after another towards the grove. In the first silence, in the chase and under the Mahua nobody speaks.

## 4. What she touches

| | |
|---|---|
| Steps, landings | as before: moss, leaves, wood, stone, water |
| Jump | a foot pressing off and cotton moving (4 takes) instead of a tone |
| Scarf | a new 10 s cloth loop, louder with speed |
| Ferns and bushes | a soft swish as she passes one, at most every 1.5 to 3 s |
| Old wood | takes her weight with a low creak, at most every 5 s |
| Gusts | arrive as leaves over her head, with the picture's own gust |
| The floor | a small rustle, or one mahua flower coming down, every 9 to 21 s |
| Something hidden | the leaves opening and the old wall waking: the call, once, far off. No fanfare |

## 5. In Godot

- `src/sound.gd`: new bus **Wildlife** beside Music, Forest (the ambience) and Effects. It follows the slider "The forest". `cry()` for animals, `score()`, `score_away()`, `score_part` for the chapter's music (two players that melt into each other). Channel taps are turned, never the volume of a playing sound (the crash in [KNOWN_ISSUES.md](KNOWN_ISSUES.md)).
- `src/wildwood.gd`: who speaks, where and when; touch; music; the tree. It leaves with the chapter and takes its sounds along.
- `src/chapter1.gd`: the zones of air. `src/place.gd`: `thin`. `src/world.gd`: `hop`, `cloth`, which a chapter may replace. Their defaults are the old sounds, so nothing changes elsewhere.
- Making: `art/studio/wildlife.py`, `art/studio/chapter1_audio.py`. Prompts, dates and ids: `art/sfx/prompts.json`. All sounds measured: [SOUND_REGISTER.md](SOUND_REGISTER.md).
- Looking at the whole mix of a run: `tests/chapter1.tscn -- --listen` with `--write-movie`, then `art/studio/mix_audit.py`.

## 6. Still open

- **Nobody has listened yet.** Everything was chosen by measuring and by looking at spectra.
- Footsteps are still generated; a phone recording of real soil and leaves would be better.
- A Gond musician, paid and credited, would make this music true.
- ElevenLabs marks music on the Starter plan for individual use, with games allowed only under its "indie game" limits. Confirm before selling.
