# The sound of the other levels (0.47)

Asked for by the lead on 30 Dec 2026: the sound of [Chapter 1](CHAPTER_1_AUDIO.md) for every chapter. Same rules: one animal at a time, then a pause; music that visits and leaves; never more than two or three layers of air; silence is part of it.

**Nobody has listened yet.** All of it was chosen by measuring and by looking at spectra. The lead's ears decide.

## Who lives where, and what plays

| Level | Animals | Music | On her legs, on the ground |
|---|---|---|---|
| Lamp Road | dove and cuckoo as it gets dark; then nightjars, scops owl, jungle owlet, frogs at the stream | night | leaves |
| 2 The River's Memory | kingfisher, waterhen, lapwing, bulbul, coucal, frogs; the whistling thrush in the gorge. Where it is grey: only dove and lapwing, far apart. When the water is back, so are they | river; the deep (from Chapter 1) where it is grey | leaves; fish break the surface |
| Water Stairs | kingfisher, whistling thrush, waterhen, drongo | river | the same |
| 3 The Bamboo Realm | puff-throated babbler (three falling notes), jungle babblers, iora, shama, junglefowl. In the rain only toads and frogs. After the night the whole choir | bamboo | canes and thin leaves |
| Ridge of Winds | crested serpent-eagle, kite, francolin in the grass | bamboo | dry grass |
| 4 The Spirit Woods | jungle owlet, scops owl, two nightjars | night | leaves |
| Night Garden | the same, and toads in the hollow | night | leaves; flowers fall |
| 5 The Lost Patterns | brown rock chat, which really nests in old walls; Indian robin, hoopoe, parakeets, sunbird | ruin | bits of wall trickle down |
| Stepped Well | the same; when the water returns, kingfisher and bulbul | ruin, then river | the same |
| 6 The Heart of the Mahua | night birds outside; inside nobody, only the wood settling; at dawn the choir | heart | |

## Where nothing speaks and no music comes
Baghdev is near · the Watcher is near · every chase, ride and battle · scenes · the sky road · the last wall in Chapter 5, which has silence before it · the climb and the end of Chapter 6, which belong to the lead's title song.
In a memory (Chapters 5, 6, the well) the animals and the music of now step back, and the village is heard instead.

## The music
Five pieces of 96 seconds, each made with Chapter 1's piece as its reference. River, bamboo and heart are in its key and hold the same falling call, A F D. Night and ruin came back from the machine with the same tune in major. Kept on purpose: a dream and a memory are lighter than what is there now. The two wordless women of Chapter 1 are laid in, far off. They do not hum: the hum belongs to the old woman.
A piece plays once, rises over 6 seconds, and is followed by 75 to 115 seconds without music. Say "inspired by the folk music of central India", never "Gondi music".

## The animals
24 new kinds, 30 recordings from India: [CREDITS.md](CREDITS.md). All can be found in or at the edge of the forests of central India; one frog was left out because it lives only on the west coast. The grey junglefowl and the whistling thrush reach central India only in the Satpura hills **[REVIEW: someone who knows these forests]**.

## In Godot
- `src/living.gd`: the table `PLACES`, one entry for every level, and the engine. `src/chapter.gd` starts it. Chapter 1 keeps its own, `wildwood.gd`.
- Each level says how it is there with `hearing()`: "", night, rain, dawn, grey, then, inside, water, or none.
- `src/place.gd`: the old made-up birds and owls are left out where there are real ones.
- Making: `art/studio/chapters_audio.py`, `art/studio/wildlife.py`. Prompts and ids: `art/sfx/prompts.json`.
- Test: `godot --headless --fixed-fps 60 --path game --script res://tests/voices.gd`

Measured in the game's own mix: with music 2 to 4 dB louder than without.

## Her hand (0.48)
The lead, after listening to 0.47: the sound of E / X is "too sharp, that ting cling". It was a bell made by our own code: a pure tone at 440 to 587 Hz that rang for 2.4 seconds, at full loudness, with every press.

| | Before | Now |
|---|---|---|
| She reaches out | the bell | her sleeve |
| Her hand arrives | a chord of bells, or a dull pat | her hand on moss, stone, bark, leaves or water: what she touches decides, or else the ground she stands on |
| Something answers her | the same chord | one hollow wooden note, A, D or G, the key of the music, half a second long, and leaves that stir |
| A flower picked | a bright drop | a small pluck and a petal |
| A feather found | a bird's shrill call | the feather in the air, and one low wooden note |

The lamp before the Watcher (0.68): each time its flame sinks it flutters (`flicker`, cut from `post_light`). Until then it asked for a sound that was not there, and a woodpecker with the same name made the telephone tremble.

A checkpoint (0.63), in the lead's words: "Deep wooden resonance, a distant bamboo flute and a warm sustained note. Ancient, spiritual, rooted." All of it is one note, D, so there is no melody and it fits all the music. In 0.64 cut from 5.2 to 1.3 seconds, the stroke and one breath of the flute, further away: "just a glimpse". Before it, in 0.62, four rising notes: the lead heard a jingle. **No jingles in this game.**

Rule: **nothing she touches rings.** No metal, no glass, no bells. Code: `_hand_on` in `game/src/chapter.gd`. Making: `art/studio/hands.py`.

## The overhaul (0.72)
**One theme.** A F D, falling: the call of the Mahua, and of the grandmother, never said. Every new piece took the wood's piece as its reference.

| Where | Piece | Who carries the call |
|---|---|---|
| Lamp Road | `score_lamps` | felt piano, a flute far off |
| Water Stairs | `score_stairs` | flute over a rippling piano |
| Ridge of Winds | `score_ridge` | high flute over wide strings |
| Night Garden | `score_garden` | high felt piano, violins like glass |
| Stepped Well | `score_well` | cello, answered from below |
| Painted cave | `score_cave` | deep flute in stone |
| River, bamboo, night, ruin | the old piece and `_b` in turn | cello and piano; two flutes; viola; a violin that forgets |
| A level begins | `arrive_*` | the instrument of the place, 12 to 17 s, under its name |
| She learns something | `wonder` | piano, three notes |
| A level ends | `leave` | strings, piano, the flute's last note |
| She glides | bed `glide` | nobody: D and A, so that it goes with every piece |
| After the last scene, page of thanks | `home` | everyone, from minor into major |

Rules kept: no guitar, no bells, no jingles, no drums; quiet; it visits and leaves; none near Baghdev or the Watcher, none over a scene, and "Music: off" means off. The two women of `voices.mp3` are not in the new pieces.

**The sounds** (`art/studio/overhaul.py`): each begins when the old one began. Deep ones got overtones, because a telephone cannot play 90 Hz.
**Choosing**: `earshot rank` against a plain description, then our own measuring. Prompts and ids: `art/sfx/prompts.json`.

### Which of the two (0.73)
| | |
|---|---|
| Old ones back (30) | the petal's tap, rustle of leaves (3), footsteps where there is no ground of its own (5), hop, knock, twang of the cane, splash, wings, the forest waking (`wake`, `sing`), a creature set free, the Fade's roar and its retreat (`roar`, `held`), the stone's answer, the memory, one far sound; the air of the forest, lonely wood, leaves, insects, mist, morning, under water, the loose scarf |
| New ones stay (43) | landing, scarf opening, rush, staff, hit, hurt, coming up for air, swimming stroke, bubbles, mushroom, creak, crack, hooves, bloom, lamp, the great tree's note, growing roots, caught, the Fade's presence, falling tree, flood, thunder, four far sounds, eight drops in the mist, the hollow's breath, rolling stone, gallop, river, rapids, falls, storm, cave, night |

**How to match a new sound to an old one**: by what is heard above 250 Hz, not by the whole. And its loudest point belongs where the old one had it.

### Under his voice (0.74)
`Sound._give_way`. While the storyteller speaks, and for 0.7 s after:
- **Music of the scene:** no fall. A compressor on its channel holds it even (-40 dB, 3:1, +18 dB), mixed in over 0.7 s and out over 2.4 s.
- **Other music** -5 dB, **forest** -9, **effects** -11, **animals** -12.
- `SOFTLY`: lines he almost whispers, played 2 to 4 dB louder.
- Two rests are the music's own and stay: before the humming in Chapter 4 ("In the dark, someone was humming"), and the very last line of the game.
