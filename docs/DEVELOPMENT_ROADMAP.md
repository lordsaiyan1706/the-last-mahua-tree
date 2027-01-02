# Development Roadmap

Done means seen working. ✅ done · 🔶 in progress · ⬜ to do · 🔒 waiting for the project lead

## 0. Fresh project ✅
Audit, reset in place, Godot chosen and run, documents written.

## 1. Art direction ✅
- ✅ References analysed, art bible, palette, asset sizes and names
- ✅ Illustration kit
- ✅ Concepts: Traveller, Mahua (three states), forest (six layers)
- ✅ All of it running in the engine with wind, light and the fade/bloom moment
- ✅ Baghdev concept: direction approved 27 Dec 2026

## 2. Characters 🔶
- ✅ Refinement and specifications for both: turnaround, poses, expressions, silhouettes, joints, colour
- ✅ Traveller in Godot: idle, walk, run, skid turn, jump, fall, land, climb, reach, blink; springs and scarf
- ⬜ **Next:** your feedback on how she moves, then fine tuning
- ✅ Baghdev: walk, breathing, tail, eyes, turning

## 3. Environment 🔶
- ✅ Visual evolution: painted golden forest, the glade, the old root vault; light on the Traveller ([details](VISUAL_EVOLUTION.md))
- ✅ Ground with slopes, ledges and chasms, boughs, vines, root bridge, gate, stone, lamps, lights, flowers, feathers
- ✅ Deer and small birds
- Settlement huts 🔒 (how they should look)

## 4. First playable 🔶
- ✅ [Chapter 1](CHAPTER_1.md) complete from start to finish, with saving and a pause menu
- ✅ First play by you: boring. Answered with the glide, mushrooms, warm air, the Fade chase and sound
- ⬜ **Next:** you play it again; the chase, glide and sound are tuned to what you feel
- ⬜ Ideas not built yet: a companion bird 🔒, swinging and breaking branches, flowers that heal the forest, light-carrying puzzles

## 5. Vertical slice ⬜
Chapter 1 at release quality: richer sound, settings. 🔒 Baghdev, the settlement, cause of the fading.

## 6. Remaining chapters 🔶
- ✅ [Chapter 2, The River's Memory](CHAPTER_2.md), first version, played only by the automated player
- ✅ [Opening, title screen, full pause menu, saves per chapter](OPENING_AND_MENUS.md)
- ✅ [One story through all chapters](STORY.md), with a cinematic at the start of each
- ✅ Combat, four wisdoms and the Choked Root in Chapter 2; the long opening with the painted village
- ✅ Movement with weight, landings, feelings and idle habits, in every chapter
- ✅ One showpiece section, gorge to grey lake in Chapter 2, played only by the automated player
- ✅ [The living forest](LIVING_FOREST.md): colour, plants and music follow her; four optional songs
- ✅ [Public demo and trailer](DEMO.md) built, not published; **on hold**, the lead wants the game first
- ⬜ **Next:** five people play the demo while you watch; you play the showpiece and the living forest; then the rest of the game is raised to it
- 🔒 Your corrections to the [village](VILLAGE_RESEARCH.md)
- ✅ [Chapter 3, The Bamboo Realm](CHAPTER_3.md), first version, played only by the automated player
- ✅ [Chapter 4, The Spirit Woods](CHAPTER_4.md), first version, played only by the automated player
- ✅ Baghdev's first scene, at the end of Chapter 4
- 🔒 The questions left open in [his rules](characters/BAGHDEV.md)
- ✅ [Painted gouache](ART_DIRECTION.md) in every chapter, the village, the creatures and the girl; [asset library](ASSET_LIBRARY.md)
- ✅ (before that) art direction settled: the vibrant, moody forest, now in all six chapters; the Traveller redesigned
- ✅ [Chapter 5, The Lost Patterns](CHAPTER_5.md) and [Chapter 6, The Heart of the Mahua](CHAPTER_6.md), first versions, played only by the automated player
- ✅ [Android](ANDROID.md): touch controls and a test build, never run on a phone
- ✅ Sound of mist: hush, tings, far things, slow fades
- ⬜ **Next:** you play all six and the phone build; then the story is decided and the cinematics follow it
- 🔒 The story ([STORY.md](STORY.md) describes the version you did not like; the missing brother was your favourite of the new ideas)

## 7. Sound, cinematics, accessibility, performance, release ⬜

## 0.22, 29 Dec 2026: two new levels
[The Lamp Road](THE_LAMP_ROAD.md) between Chapters 1 and 2, [The Ridge of Winds](THE_RIDGE_OF_WINDS.md) between Chapters 3 and 4. Each has an opening scene, an ending, spoken lines and its own sounds. The older levels are unchanged, except that Chapters 1 and 3 now lead to the new ones. New tests: `lamps`, `ridge`, `joined`, `monkey`. Next: people playing it.

## 0.23, 29 Dec 2026: after the first play on a phone
The wide gap on the ridge can be crossed as its hint says; the ridge has a new painted land; both new levels open on the grandmother's wall like the chapters.

## 0.24, 29 Dec 2026: the title screen
The lead's picture is the title screen, with the girl at the roots and a flower in her hands.

## 0.25, 29 Dec 2026: The Lamp Road's lifts
Nobody can be trapped at a lift any more. Lesson from two levels in a row: the automated player knew where to stop and what to press. Every new thing now also gets a test that uses it clumsily.

## 0.26, 29 Dec 2026: gamepad in the menus, hold to skip

## 0.27, 29 Dec 2026: the skip sign goes when the scene is over

## 0.28, 29 Dec 2026: the storyteller's 17 oldest lines, recorded again on the paid plan

## 0.29, 29 Dec 2026: Chapter 1 as the benchmark
The sound crash is cured, four volumes, ground underfoot, places, wind, animals with voices, six moments. All in [CINEMATIC_LOG.md](CINEMATIC_LOG.md). Next: the lead hears and plays Chapter 1; then Chapters 2 to 6.

## 0.30, 29 Dec 2026: fewer sounds, and rests
Chapter 1 mixed again, music can be switched off, a word about headphones before the opening. [CINEMATIC_LOG.md](CINEMATIC_LOG.md).

## 0.31, 29 Dec 2026: the clean mix, places and moments in all levels
Ten levels follow Chapter 1. [CINEMATIC_LOG.md](CINEMATIC_LOG.md). The older, fuller mix is kept in [SOUND_MIX_FULL.md](SOUND_MIX_FULL.md). Next: people playing it with headphones.

## 0.32, 29 Dec 2026: music in four places, small lives in every level
[CINEMATIC_LOG.md](CINEMATIC_LOG.md). Next: the lead listens to the four places.

## 0.33, 29 Dec 2026: the Watcher comes back
[Chapter 5](CHAPTER_5.md) has a new stretch: the Watcher follows light. Played only by the automated player. Next: the lead plays it.

## 0.34, 29 Dec 2026: the last wall, the well and the heart are one story
[STORY.md](STORY.md). Next: does a person who has not been told understand it?

## 0.35, 29 Dec 2026: the ending is the player's
[CHAPTER_6.md](CHAPTER_6.md): letting go by hand, the wave of blossom, the view, and one last puzzle of breath, light and memory. Played only by the automated player. Next: people play it.

## 0.36, 29 Dec 2026: the morning under the tree
[CHAPTER_6.md](CHAPTER_6.md): the view over the land is out. The animals come, Baghdev comes, she rests for the whole title song. Next: the lead watches it.

## 0.37, 29 Dec 2026: Chapter 1 begins to grow
[EVOLUTION.md](EVOLUTION.md) is the plan. First step: the breathing hollow and the first sight of the Mahua. The last bridge of the Lamp Road holds 6 s in the dark, not 4.6: the test found it let go too early. Next: the lead plays it, then the chase and the deer's glade.

## 0.38, 29 Dec 2026: the hollow without the cliff
The crest and its view are out; roots close the way, and the last breath opens them. The boulder on the bough has room behind it now.

## 0.39, 30 Dec 2026: the chase in three parts
[CHAPTER_1.md](CHAPTER_1.md). A mushroom no longer throws its own picture across the screen when the game stutters. Next: the lead plays it; then the deer's glade.

## 0.40, 30 Dec 2026: the first hidden place
[CHAPTER_1.md](CHAPTER_1.md): a painted house behind the leaves where the game begins, with one true thing about Gond walls. Next: the lead plays it; then one hidden place for each chapter, if it is liked.

## 0.41, 30 Dec 2026: the deer is heard
[CHAPTER_1.md](CHAPTER_1.md). Also a fault in the mixer (`sound.gd`): a soft bed could not begin on a screen faster than 60 pictures a second, because its first step was too small to count. At 120 a second everything asked for at 0.5 or less stayed silent. Now it begins (`tests/sound.gd`). Next: the lead listens, on the phone.

## 0.42, 30 Dec 2026: the deer is the way in
The lead played 0.41: the hollow could be jumped, a scared deer could be chased, the leaves could be passed without it, and it ran badly. All four changed: [CHAPTER_1.md](CHAPTER_1.md). Next: the lead plays it on the phone.

## 0.43, 30 Dec 2026: the sound of Chapter 1, the standard for the rest
[CHAPTER_1_AUDIO.md](CHAPTER_1_AUDIO.md), [CREDITS.md](CREDITS.md). Three related pieces of music, fifteen kinds of real Indian animals with their perches, new air, and the Mahua scene for the ear. Found by recording the real mix: the song of the light ones played through the whole Mahua scene. Next: the lead listens, with headphones and on the phone. Only then the other chapters.

## 0.44, 30 Dec 2026: the Watcher has a body
A painted creature in place of the three legs of dead wood, after the lead's picture, and an old hall where it sleeps until it is woken ([Chapter 5](CHAPTER_5.md)). Played only by the automated player. The picture was made by the lead with AI. Next: the lead plays it.

## 0.45, 30 Dec 2026: the Watcher is in the memory too
The lead played 0.44 on a phone: pressing Y again and again got past it. Now it is a dark shadow in her memories and sees her there as well ([Chapter 5](CHAPTER_5.md)). Next: the lead plays it again.

## 0.46, 30 Dec 2026: how she meets the Watcher
A painting of it among the villagers, a lamp that dies, an eye that opens in the dark ([Chapter 5](CHAPTER_5.md)). The lead's scene. Next: the lead plays it.

## 0.47, 30 Dec 2026: the sound of all chapters
What Chapter 1 got in 0.43 the ten other levels have now: [SOUND_OF_THE_CHAPTERS.md](SOUND_OF_THE_CHAPTERS.md). Five more pieces of music, 24 more kinds of real animals, touch and air for each place. Next: the lead listens.

## 0.86, 1 Jan 2027: from place to place behind the trees
The lead's five points after playing 0.85.
- **Cinematic transitions, everywhere a level begins or ends** (`src/passage.gd`, `journey.gd`): dark near trees pass before the picture, and behind them another place comes out. No more fading to black and back. While the next level is made ready the golden petal drifts there, as before. Leaving (`depart()` in `chapter.gd`): a wind goes ahead, the picture follows it, and where there is ground she walks after it. Arriving (`enter()`): the picture is ahead of her and high and comes down to her; she is free from the first moment. A scene that plays by itself still opens out of the dark.
- **The storm that sometimes did not come:** the grey storm of Chapter 1 and 5 came only if the light flower just before it had been touched with both feet on the ground. Who ran or leapt past it never met it. Now a flower counts when she passes or leaps over it, and the storm comes in any case.
- **The opening song is the old one again**, and the village remembered with it. Only the hand drum under the walking villagers is taken out of it (`art/studio/music_086.py`).
- **Quieter:** scarf (opening, air, closing), second leap, pushing and pulling: all at about half.

## 0.85, 1 Jan 2027: clear air, clear water, a plain push
The lead played 0.84.
- **Under water she could not be seen.** My doing: the new light between the trunks read the screen before she was painted, and the water behind it then showed that older picture, without her, the fish and the plants. The light is gone; `tests/hold.gd` watches that nothing reads the screen before her where water is painted after her.
- **The mist is gone** in every level, and the light that came with it. Wind, gusts and the leaves they carry stay (`src/carried.gd`).
- **Walking against a stone no longer moves it.** Only hold RT (E; the hand on the phone) and lean. Whoever already holds it takes hold on getting there.
- **Push and pull at one pace**, 105 px/s from the first step to the last, for as long as she holds and leans. No heaves, no dust, no shaking, no strained face: she walks with her hands on it, forwards or backwards. One even sound while it moves.

## 0.84, 1 Jan 2027: hold of a stone, air with a body, and a forest that runs from her
The lead's list of 17 points and the brief "Master cinematic overhaul".
- **Push and pull:** hold RT (E; X button on the phone) and lean. One whole action for each: she braces, her hands plant, she drives, the stone goes, it settles. Pulling she leans back and drags. Dust, chips, a heave you hear and feel. Walking against a stone still pushes it. `_hold_on` in `traveller.gd`, `_haul` in `puppet.gd`, `_heave` in `world.gd`
- **Landing:** if only her toes meet an edge she draws herself onto it (`_toes`). Gaps that are meant to be too wide stay so (`sheer`).
- **Always walking:** half a stick or a small lean of the thumb is now enough to run; keys are let go when the window loses them.
- **Reaching for nothing:** she looks at her empty hand, and what can be used near her shows its golden edge for a moment (`gold.point`).
- **Sound:** a level that is left falls silent at once (`Sound.shut`; the water of the Water Stairs went on in the menu because the old level kept running behind the curtain). Water Stairs at half its loudness. New music for the village and the memories (they share it), for the chase, and for what is found in the secret places. The checkpoint is softer, with a flute far away, and says "Game saved". Animals call from deep in the forest (`WILD` in `living.gd`).
- **The Night Garden** ends with "When you cannot see the way, lights will guide you", and lights go ahead of her: the Lamp Road comes next.
- **Air in every level** (`src/veil.gd`): mist lies in three layers between the rows of trees, goes with the wind, parts where she runs (`veil.gdshader`); light falls between the trunks as this forest lets it through (`through_trees.gdshader`); gusts carry leaves through the picture.
- **Weight in every level** (`weighty`), and further than before. Not where Baghdev is (`untouched` in `chapter4.gd`): his stretch is node for node as it was.
- **Animals** (`src/gentle.gd`): who comes quietly may stand near them, who runs sends them away. Langurs leap into the leaves, deer go in among the trees, birds and owls fly, a porcupine scuttles off, a peacock rattles its fan, a tortoise draws itself in. They are back when she has been gone for a while. Fewer painted slabs and pots, and no drawn deer, birds and fish on the trunks.
- **Leaves no longer end in a straight cut** (`art/studio/soft_edges.py`).
- Not measured on a phone: the mist and the light cost something. If it stutters: Settings, graphics, Low leaves them out.

## 0.83, 1 Jan 2027: quiet words, and a wall that needs the scarf
- **Prompts** are small and plain again, say what they do, and fade. On the phone the button itself is lit, with a small word over it. They no longer tremble, jump or change before one's eyes. docs/HINTS.md
- **Chapter 1, the first wall:** only the scarf and a rising wind lead over it, so nobody walks past the stone any more. docs/CHAPTER_1.md

## 0.82, 1 Jan 2027: weight (Chapter 1 first)
Asked for by the lead with a film of Ori: everything should have weight and answer. Taken from it is how things behave, not how they look or sound.
- **What she stands on gives** (`src/yield.gd`): boughs and the fallen log sink, lean to her side, rock and come to rest; birds, a song, a stone go with them, and so does she. Only the pictures move: no leap has changed.
- **Trunks sway**, slowly, with their crowns. All plants go further in a gust; what hangs is brushed aside by her (`WEIGHTY`, `TRUNK` in `flora.gd`). Only where `weighty` is set: Chapter 1 for now.
- **She (every level):** her back, neck, head and free arm come after the pose and go a little past it (`LOOSE` in `puppet.gd`); wind has a direction for her scarf, skirt, hair, basket and back; the open scarf fills with a small bounce and she hangs under it like a pendulum.
- **She moves in every picture.** Her body was worked out 60 times a second; on a phone that shows 80 to 120 pictures she stood still in up to every other one.
- **The sound of the scarf is new** (`art/studio/scarf_sound.py`, made in code, no recording): `scarf_up`, `scarf_air`, `scarf_down`. The old loop was nearly all hiss (centre 7,350 Hz); the new one is warm air with a breath of D and A (centre about 520 Hz).
- Tried and taken back: a slower build-up of her speed. It cost her run-up, and the automatic player missed the chasm.
- The Watcher far off: trunks that pass before it are seen as trunks.

## 0.81, 1 Jan 2027: no line through wide trees
- The lit side of a trunk switched from right to left in one step where the sun stands on the screen, which cut wide trees in two with an upright line. It now passes over gradually (`facing` in `depth.gdshader`).

## 0.80, 1 Jan 2027: boughs of different trees, roots on the ground, the Watcher deep in the wood
- **Boughs to stand on** come from four trees (`bough_kind` in `chapter1.py`, chosen by `limb` in `stage.py`): the old limb, two thin ones grown round each other, an old hooked root, and a dead broken one. All share one upper line, so no leap changed. In the chase the broken one means: this gives way.
- **No root in the air.** A grassy bank (`bank`) lies behind the way at the Mahua, and the great trees stand on it. Near trees over a gap come from below the picture (`bottomless`). Two trees of the chase moved in from the edge.
- **The Watcher before its own chapter** walks behind two rows of trees, smaller; only trunks pass before it (`_glimpse` in `chapter.gd`).
- **Baghdev's silence:** a gust or a call that had begun before no longer runs on into it (`Sound.still_now`).
- `_map_the_land` no longer depends on the order of the land's lines. Ground tiles are stored with light compression (0.93), which makes the builds smaller.

## 0.79, 1 Jan 2027: Chapter 1, a place for every stretch
After an audit of 0.73 the lead chose: Chapter 1 first.
- **Six new trees** (`art/studio/trees.py`): a giant with square bark, a banyan with its roots let down, a hollow one that can be seen through, two leaning from one foot, a pale smooth one, a dead broken one. Each stretch has its own mixture (`GROWS` in `scene_chapter1.py`).
- **Four landmarks:** the hollow giant behind the stone where the scarf wakes, the banyan over the breathing hollow, the broken tree in the chasm of the chase, the leaning pair before the Mahua.
- **The Mahua** is 1.7 times as large and stands on a hill behind a hollow. In her first minute she sees it far off, bare, as the opening leaves it.
- The first ground rises and falls a little. Nothing of the way, the leaps or the puzzles was changed.
- Not yet done of the audit's list for Chapter 1: more shapes of boughs to stand on, a shorter opening, the chase's front.

## 0.78, 1 Jan 2027: one face, and a shape without a light
- Her face at rest is always the painting from the side, in play and in the scenes ([TURNING.md](characters/TURNING.md), "One face").
- The Watcher, seen far off in Chapters 1 and 2, is only a dark shape: no eye, no glow, no beam, no pattern. Its light belongs to its own chapter.

## 0.77, 1 Jan 2027: no dots behind her
The lead: "Remove those painted dots, when she jumps swings". The trail along leaps, glides and staff swings is gone.

## 0.76, 1 Jan 2027: the forest is the wall
The lead, with a film of Ori: "Still that depth and dynamism is missing."
- Dark earth and bark, lit at the edge; she is the one red thing. Rows of dots as on the walls, brought out by light. Her leaps and the swing of her staff are painted into the air.
- Every level has a light of its own. Baghdev's scene is as it was.
- All of it, with what was measured: [ART_DIRECTION.md](ART_DIRECTION.md), "The forest is the wall".

## 0.75, 1 Jan 2027: wind and weight
The lead: "Do not settle for making plants move. Make the entire forest feel alive, grounded, interconnected and cinematic."
- One wind for everything, with calms, direction and gusts that travel. Every plant answers as what it is: a spring, a fishing rod, a pendulum.
- Grass remembers her. Butterflies sit on real leaves. A flower opens when one stands still. Leaves come from crowns, dust from mushrooms.
- Trunks are round and stand in their own shadow.
- All of it: [WIND_AND_WEIGHT.md](WIND_AND_WEIGHT.md).

## 0.74, 31 Dec 2026: the music does not stop for him
The lead: "Hear the cinematics dont you think the voice over should not stop the music? It becomes so sloopy there."
- All ten scenes were recorded and measured. With every line everything fell by 21 dB, to about 30 dB under his voice, and jumped up after it.
- Now the music goes on under his words, about 8 to 20 dB below him, and even: its soft notes no longer vanish. It comes back over 2.4 s, and stays down between two lines close together.
- Moth wings, lamp clicks and the hum no longer talk into his lines. Eleven very quiet lines are played 2 to 4 dB louder; the recordings are untouched.

## 0.73, 31 Dec 2026: the better one of the two
The lead: "Bring the old leaf tap back, some of the things are worse. Compare both the versions and the mixing and decide."
- Every pair was compared: how well it fits its moment (a listening model), sharpness, ringing, length, when its loudest point comes, how loud it is where ears and telephones hear. A new sound stays only where it is clearly better; in a tie the old one is back.
- **30 old sounds are back**, the petal's tap and the rustle of leaves first. **43 new ones stay.** The list: [SOUND_OF_THE_CHAPTERS.md](SOUND_OF_THE_CHAPTERS.md).
- **The mix of 0.72 was wrong**: loudness was matched with the deep bass in it, of which the old ones had much. So new ones stood out by up to 11 dB, others were lost. Now they are matched above 250 Hz.
- Late ones come in time again: thunder after its flash, the forest's bloom, the fall of a tree.
- The air under the scarf and the first notes of a level are softer.

## 0.72, 31 Dec 2026: the sound of the whole forest, anew
The lead asked for a complete audio overhaul: nothing made by our own code any more, music of the quality of Ori, GRIS and Planet of Lana, with its own Central Indian voice.
- **74 sounds of our own code are gone.** ElevenLabs made all of them anew, same names, same moments, same loudness; the old ones clipped, these do not. Her steps, jumps, landings, the staff, the scarf, all water, the lamps, the answers of stone and tree, the whole voice of the Fade, storm, and every bed of air.
- **21 new pieces of music**, all built on the wood's piece of Chapter 1, so the falling call of the Mahua (A F D) runs through the game. Lamp Road, Water Stairs, Ridge, Night Garden and Stepped Well no longer borrow the music of their neighbours; long chapters have a second version that takes turns; the painted cave has its own.
- **New moments**: the first notes of the call when a level begins, on the instrument of that place; a small phrase when she learns something; a phrase of rest when a level ends; an open fifth in the air while she glides; and, after the last scene and on the page of thanks, the whole theme, home at last.
- Where a fight or a being of light brings music, insects and the water's edge step back.
- Kept: the lead's own songs, the storyteller, everything ElevenLabs had made before, and the real animals recorded in India.
- Not heard by whoever made it: chosen by measuring and with a listening model (earshot). The lead's ears decide.

## 0.71, 31 Dec 2026: no roll
The lead: the forward roll in her second leap "makes it look worse". It is gone; she leaps the second time as she did before 0.70. Everything else of 0.70 stays.

## 0.70, 31 Dec 2026: one forest, dark and deep
The lead's four pictures and brief: a cinematic look in every chapter, and movement that flows.
- **Air and depth.** What stands behind is a shape in the mist, in the deep teal of its place; what she walks on takes the light, in the colour of the sun of its place. Done in the paint itself (`depth.gdshader`), not by a dark sheet over it. All palettes are deeper. Sunbeams fall in one or two places, not everywhere.
- **Room.** Half the bushes, grass and ferns, a third of the floating dust and falling leaves (`Stage.ROOM`). Decided by place, so nothing else in a level moved.
- **Gond art where it means something**: great trees, logs and boughs, thresholds, old houses, stones of the story. Ordinary earth and bark are bare (`HONOURED` in the land scripts, `Stage.composed`).
- **Leaves at the edge of the picture** (`lens_leaves.gd`): soft dark shapes from below and above on every screen, never before her, never under water or over a told story.
- **She is seen first**: her own colours however dark the place, a warmer and wider edge towards the light, a firmer shadow under her feet.
- **Movement**: [MOVING.md](characters/MOVING.md). Curves in place of switches, a round top to the jump, a roll in the second leap, forgiven corners and rims, smooth on fast screens. A jump is as high, long and far as before.
- **Camera**: goes before her on a spring; looks down in a long fall and up in a great throw; opens slowly when she stands and looks about.
- What is dark and near grows thin when she comes behind it, and the picture rises with her when she goes higher than one jump.
- Repaired: a pushed stone stood still in every other step on some ground.
- Repaired: the golden edge of the springing bamboo was a broad orange strip.
- Speed on the phone was left out of this pass on purpose, as the lead asked.

## 0.69, 31 Dec 2026: nothing lies in wait unseen
The lead: "some enemies hide behind these structures and are not visible".
- In every level the painted stones, jars, animals and plants are drawn behind the enemies now (`Stage.folk` in art/studio/stage.py). Until now they were drawn before them.
- Big stones keep 270 px away from an enemy that stands still. One in Chapter 3 and one in Chapter 4 moved.
- A breath of pale mist behind each enemy, as behind her: black before black could not be read.
- `tests/seen.gd` checks all of it.
- Repaired: since 0.62 the ground of the secret place in Chapter 1 was missing from the data, so a boulder there was set down in the air when a save was read, and the dust of its wind rose from the wrong height.

## 0.68, 31 Dec 2026: a body with weight
The lead: stuck inside a wall; the bamboo and the ropes feel weightless; ropes as thin banyan roots. See [SWINGING.md](characters/SWINGING.md).
- **Never inside rock.** On a rope or a bamboo she was moved without asking whether anything stood there. Now she meets walls like anywhere else, and if anything ever puts her into rock she is out again within a few frames, in every level.
- **The swing** is a pendulum with her weight at its end. Letting go keeps the speed she has.
- **The bamboo** is a spring that her weight bows; it throws her, and sways on.
- **Banyan roots** instead of ropes, hanging from a mossy limb.

## 0.67, 31 Dec 2026: fewer words
The lead: prompts smaller, less in the way, and fewer; the checkpoint explained only in Chapter 1. See [HINTS.md](HINTS.md).
- A third smaller, fainter ground, lower. They stand for a moment and go; what has been seen twice is not repeated.
- "E to touch" becomes only the key after three times.
- The hidden cave of Chapter 2 can no longer be seen from the pool above it.

## 0.66, 31 Dec 2026: where the old fish lives
A second secret place, in Chapter 2. See [CHAPTER_2.md](CHAPTER_2.md).
- A hidden river under the first bank, and a painted cave. The old fish swims there; nothing says so.
- A new painting whose colours wake one by one, and a new card: what Gond painters made their colours from.
- The hint "Follow the old fish" is gone.
- On the way: butterflies no longer fly under water; her hand on the old wall in Chapter 1 is heard again (its sound had been missing since 0.48).

## 0.65, 31 Dec 2026: her face again
The lead: in the cinematics her expressions were gone. Since 0.57 she had been turned 40 degrees into the painted wall there.
- In every scene she is seen from the side, and turns a little towards us and back. Each feeling has its own angle. See [TURNING.md](characters/TURNING.md).
- The same in the levels, when she wonders at something or touches it.
- The staff no longer stands before her face when she is sad, afraid, cold or reaching.
- Chapter 5: the near picture shows all of her head on a wide telephone.

## 0.64, 31 Dec 2026: a glimpse
The checkpoint's sound is 1.3 seconds instead of 5.2: the deep stroke and one breath of the flute, some way off.

## 0.63, 31 Dec 2026: ancient, spiritual, rooted
The checkpoint's four rising notes were a jingle. Now: one deep stroke on a hollow trunk, a warm held note that grows out of it, a bamboo flute far away. 5 seconds, all on D. Made with ElevenLabs, three layers. `art/studio/checkpoint_sound.py`.

## 0.62, 31 Dec 2026: this is a checkpoint
The lead: say what a checkpoint is, give its flower another colour, and give it a rewarding sound. See [HINTS.md](HINTS.md).
- Its flower and its light are turquoise, asleep and awake, in all levels.
- The first one of a journey says what it is. The pause menu says "checkpoint" too.
- A sound of its own, made with ElevenLabs: four rising wooden notes and petals.

## 0.61, 31 Dec 2026: no wrong push
- ✅ The breathing hollow of Chapter 1: both boulders go either way, and any two closed mouths open the roots. No stone in the game goes only one way any more: [CHAPTER_1.md](CHAPTER_1.md)

## 0.60, 31 Dec 2026: weight, wind, and a nearer eye
- ✅ **Landing:** a fifth of a second before the ground her legs reach for it, her toes come up and her free arm rises. Then she gives way, deep if she stands, less if she runs on, and comes up a little too far before she is still. The staff stays before her until then. More dust, rolling outwards; the picture dips a little further (`puppet.gd _see_the_ground, land`, `world.gd _touchdown`)
- ✅ **Shawl:** heavy at her neck, light at the ends; the air lets go and takes hold again, more so in the gusts of a level; a landing runs down it like a wave; it turns its edge to us as it flutters
- ✅ **Camera:** it leans to a gap, a wall or a foe before she is there, and opens by at most 4 % (`world.gd _look_forward`). Not in scenes, not in water, not near Baghdev
- ✅ **On the glass:** painted buttons in the gold of the menus, each with a picture of what her hands will do and the letter of the hints; lit by the place she is in; one that is not needed steps back (`art/studio/touch_buttons.py`, `touch.gd`). The places and sizes that answer the thumb are as before
- ✅ **Nearer to her:** where she herself is what a moment shows, the picture comes 17 % closer (`chapter.gd _moment`). Wide looks stay wide, and near Baghdev nothing is changed
- `tests/eye.gd` watches over the camera, `tests/motion.gd` over the fall

## 0.59, 31 Dec 2026
- ✅ The card at the old house is headed "Gond heritage"

## 0.58, 31 Dec 2026: one continuous turn
- ✅ Twice as many painted sides, bent into one another; head, shoulders, hips, feet and shawl each in their own time; the staff goes round under her chin: [TURNING.md](characters/TURNING.md)

## 0.57, 31 Dec 2026: she turns
- ✅ The Traveller is painted from every side and turns through them; nothing is mirrored flat any more: [TURNING.md](characters/TURNING.md)

## 0.56, 31 Dec 2026: what to press, and what can be used
- ✅ After a player's review: bold hints with keys as golden caps, and a golden edge on whatever her hands can use: [HINTS.md](HINTS.md)

## 0.55, 31 Dec 2026: one look for every menu
- ✅ Title, chapters, settings and all their pages, and the pause menu are made of the same few things; the chapters are plainer: [OPENING_AND_MENUS.md](OPENING_AND_MENUS.md)

## 0.54, 31 Dec 2026: the page of the chapters
- ✅ Six chapters on a thread, and under each the level that belongs to it: [OPENING_AND_MENUS.md](OPENING_AND_MENUS.md)

## 0.53, 31 Dec 2026: the lamp that sank
- ✅ The Lamp Road, found by the lead on the phone: jumping on the lamp while a root lifts it pressed it through the root, and under the last root the stream did not carry it. Now the root holds it and takes along who stands on it, and whatever falls into the stream floats up and is lifted again
- ✅ Tests: `tests/lamp_floats.gd` (144 jumps on four roots, and the lamp laid on the bottom in six ways)

## 0.51, 31 Dec 2026: the chosen word in the menu
- ✅ A gliding stroke with a slow gold light, two quiet wooden sounds: [OPENING_AND_MENUS.md](OPENING_AND_MENUS.md)
- ✅ 0.52: the flower on it is taken away again, the old sign is back (the lead)

## 0.50, 31 Dec 2026: light, shadow, and what was cut off
- ✅ Light falls on things, shadows have the colour of their place, the earth sinks away under her: [LIGHT.md](LIGHT.md)
- ✅ The Watcher's eye is a source of light: a shaft with dust in it, shadows behind the pillars, darkness instead of light in a memory
- ✅ Repaired: cut treetops in every forest, the severed root and straight walls in Chapter 6, bushes that floated with a hard edge, earth that ran like a tunnel (Ridge of Winds, the hanging rocks of Chapter 2)
- ✅ Tests: `tests/light.gd`
- 🔒 Needs eyes: Chapter 3's storm and Chapter 5 on a telephone in daylight

## 0.49, 30 Dec 2026: what the hands feel
- ✅ Controller vibration for the whole game, from one place: [HAPTICS.md](HAPTICS.md). Settings > Vibration: strength 0 to 10, and ground, water and wind by themselves
- ✅ Tests: `tests/haptics.gd`; recorded through all eleven levels while the automated players played them
- 🔒 Needs hands: nobody has felt it yet, on any controller

## 0.48, 30 Dec 2026: her hand
The bell on E / X is gone. She is heard touching moss, stone, bark, leaves and water ([SOUND_OF_THE_CHAPTERS.md](SOUND_OF_THE_CHAPTERS.md)). Next: the lead listens.

## 0.87, 1 Jan 2027: a girl who bends, and a wind with three moods
By the lead's three reference sheets and brief; the lead chose the cream dress and the braid.
- **Her, painted anew:** cream dress, red belt, long braid, bare feet; face, red scarf and staff as before. Everywhere in the game, cinematics too ([TRAVELLER.md](characters/TRAVELLER.md#12-the-cream-dress-087)).
- **No more paper puppet:** arms, legs and back bend as skins; dress, scarf, braid and belt are cloth and hair with weight; run, jump, landing, strike, push and pull drawn anew ([MOVING.md](characters/MOVING.md#her-body-087)).
- **The glide:** she takes her scarf up over her head, it fills from the front to the tail, lags when she steers, and comes down again when she lands.
- **Under water** scarf and hair float over her; no wind blows there.
- **Calm, breeze, strong wind** ([WIND_AND_WEIGHT.md](WIND_AND_WEIGHT.md#three-weathers-087)).
- A blow that meets something holds time for a moment; the light along the staff is much weaker.
- The creak of the basket at a landing is gone with the basket.

New test: `tests/girl.gd`. Next: the lead plays it. Open from the brief of 31 Dec: heavier water, the two brick levels painted anew, more story in the surroundings.

## 0.88, 1 Jan 2027: a button to hold with, the petal, the bun
The lead's points after playing 0.87 on a phone.
- **Push and pull have a button of their own on the glass** (RT, a stone with two arrows). Until now X did both, touch and hold, and what can be touched came first: beside the lamp of the Lamp Road X always moved its lid, and it could not be rolled at all. On the keyboard E had the same fault: now L holds. RT on a gamepad was right already.
- **The golden petal is back between levels**, as before 0.86. The trees that passed before the picture, the bars and the camera ride are out: the lead did not want them (`passage.gd` is gone). The storm that always comes, from the same version, stayed.
- **Her bun is back**, with the red tie, on its spring; the braid is gone.
- **Her picture has its smaller copies again** (mipmaps), which 0.87 had been imported without: smoother edges on a small screen.

New test: `tests/thumbs.gd`, which plays with real touches beside the lamp; the earlier tests had pressed the action itself and so never met the fault. `tests/passage.gd` became `tests/petal.gd`. Next: the lead plays it.

## 0.89, 1 Jan 2027: her run, and water with weight
- **The run** by the lead's sheet, with a sprint that comes by itself ([MOVING.md](characters/MOVING.md#the-run-089)).
- **Heavier water** ([WIND_AND_WEIGHT.md](WIND_AND_WEIGHT.md#water-with-weight-089)).

New tests: `tests/stride.gd`, `tests/heavy.gd`. Next: the lead plays it. Still open: the two brick levels painted anew, more story in the surroundings.

## 0.90, 2 Jan 2027: the overhaul
The lead's master directive: fun first, height and depth, moments to remember. All of it, with what is not done: [GAME_OVERHAUL_CHANGELOG.md](../GAME_OVERHAUL_CHANGELOG.md). The whole journey with every secret: [GAMEPLAY_WALKTHROUGH.md](../GAMEPLAY_WALKTHROUGH.md).
- Two new levels: [The Hornbill Tree](THE_HORNBILL_TREE.md) and [The Hidden Sky](THE_HIDDEN_SKY.md).
- The old run is back, asked for by the lead. The basket is used. Dive and swoop. Four lookout trees. Storm and gliding sound anew.

New tests: `nest`, `deep`, `secrets`, `lookout`, `basket`, `dive`. Next: the lead plays it. Open: the two brick levels painted anew, new ground for the seven levels that have none yet, a real phone, a Gond person's view on the hornbill and the root.

## 0.91, 2 Jan 2027: The Hornbill Tree moved
The lead: the second leap belongs to the Bamboo Realm. The level now follows Chapter 3; the chick lends nothing any more ([THE_HORNBILL_TREE.md](THE_HORNBILL_TREE.md)).

## 0.92, 2 Jan 2027: saves
Two faults the lead found.
- **A fall now takes back everything since "Game saved".** Before, she only woke at her light, and what she had taken stayed taken. Small things are given back at once; if the level itself has changed, it opens again as it was saved (under a second here).
- **Every level begins at its beginning** when one comes into it from the level before, however far one once was in it. The Water Stairs and The Night Garden still give her back to the same light of their chapter, and *Continue* goes on where she was.
- Rounds won against the Pale Moth stay won, on purpose.

New test: `tests/rollback.gd`.

## 0.93, 2 Jan 2027: the gorge in The Lamp Road
First of the older levels to get one great idea of its own (the lead chose the order). The road breaks, the lamp falls 2,100 deep, she goes after it, and a root as old as the wood carries them both over the crowns, where the road behind her takes the fire. See [The Lamp Road](THE_LAMP_ROAD.md). Two new tests: `lamps.tscn -- --from=gorge` and `-- --from=odd`.
Proposed next, not begun: a ruined tower in Chapter 5, climbed through two times; a drowned forest in Chapter 2.

## 0.94, 2 Jan 2027: the stream of The Lamp Road
Found by the lead on the phone: the stream after the gorge had no water. 0.93 had cut the ground into more pieces, and the water was still cut from the piece that used to hold it. It is now cut from its own banks. The water itself stays the heavier one of 0.89; the lead does not want the older one back.
New test: `tests/waters.gd`, every water of every level, from bank to bank.

## 0.95, 2 Jan 2027: the tower in Chapter 5
Second of the older levels to get one great idea of its own. A ruined tower that is climbed through two times, and from its top the whole settlement, dead and then alive, with everybody in it. See [Chapter 5](CHAPTER_5.md).
Also: a thin platform over her head no longer stops her from remembering (`then.gd`).
Proposed next, not begun: a drowned forest in Chapter 2.

## 0.96, 2 Jan 2027: the lead's own track
In the opening, in every memory, at the end, and from the top of the tower, in place of the plucked pieces. What goes where: [SOUND_REGISTER.md](SOUND_REGISTER.md). Found on the way: the tower's music of 0.95 was never heard; it is now, and the test listens for it.

## 0.97, 2 Jan 2027: the dark bars on phones
Found by the lead: no cinema bars on a phone. They were made for the shape 2.27:1, and a phone is nearly that itself, so 21 to 26 pixels were left. Now each takes 8.2 % of the height on any long screen (10.9 % on 16:9, as before), the storyteller's words stand in the lower one, and the picture steps back 7 % while they are there, so that nobody's feet are cut. They fit again if the screen changes its shape. Code: `bar()` in `page.gd`, `closer()` in `world.gd`. Test: `tests/bars.gd`, six shapes.
