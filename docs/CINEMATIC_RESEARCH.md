# The Last Mahua Tree: cinematic visual and audio research

Dec 29, 2026 · @Prakhar S

**The game already has a strong painted identity; the biggest gains are in sound that knows where she is, and moments that are framed on purpose.** More effect layers would add little.

1. Fix the audio crash risk and listen to every sound before adding any.
2. Give ground, places and animals their own sound: surface footsteps, biome ambience, positional sources, reverb.
3. Finish the flat painted areas and connect wind, leaves and audio so the forest moves as one.
4. Direct about a dozen short moments, mostly without taking control.
5. Prove it all on Chapter 1, then spread it.

This is research only: nothing in the project was changed and no audio was generated.

## 1. Current visual and audio audit

The picture is already layered and alive. The sound is the weaker half: no positional audio, one footstep surface, and almost every effect synthesised from noise and never checked by ear.

Basis: the code and docs at commit 6cc0bd9, plus 32 stills rendered with Godot 4.7.2 and a software renderer. Stills do not show motion or timing, and nothing was listened to. Loudness and durations were measured from the files. The game was not played by hand.

The game is six chapters and three side levels (Water Stairs, Night Garden, Stepped Well), with a procedurally animated traveller and a painted gouache style.

### What already works

| Area | What exists |
| --- | --- |
| Depth | Hills, Distance, Far, Near, play path and a foreground layer, each with its own haze |
| Living vegetation | A shader sways plants, bends them as she passes and sends a ring through the grass on landing |
| Light | Sun shafts, warm pools, lamps, contact shadows, a rim light on her, HDR glow, vignette. All painted or additive: no Godot Light2D is used |
| Atmosphere | Pollen, falling leaves, embers, fireflies, rain and lightning (3), a night shader with light holes (4) |
| Colour as story | The forest wakes from muted to full colour where she walks (Chapter 3 returns it at the end) |
| Camera | Look-ahead, vertical dead zone, landing dip, shake, focus and zoom on story moments, slow motion on two leaps |
| Story scenes | A 113 s opening, scenes before Chapters 2 to 6 and an ending, with letterbox bars and a storyteller |
| Audio mix | 24 crossfading beds, birds and insects that return with colour, random distant calls, sudden hushes, under-water low-pass, the music held even under the storyteller (until 0.73: 21 dB ducking), a limiter |
| Restraint | No music while walking, and total silence for Baghdev |

### What feels empty or weak

| Finding | Evidence | Effect |
| --- | --- | --- |
| No sound has a place | No AudioStreamPlayer2D in the project | Waterfall, fish, deer, lamps and foes never pan or come closer as sounds |
| One ground sound | 5 step files; known issue “All ground sounds the same” | Wood, moss, stone, water and roots feel identical |
| Sounds reused heavily | “wake” is triggered at 23 places, “grow” and “openair” at 12, “flower” and “feather” at 10 | Different discoveries sound like one event |
| Wildlife is mostly mute | Peacock, langur, stag, owl, parrot and others only look up | The forest reads as painted rather than inhabited |
| Little room acoustics | No reverb bus; some reverb is baked into files | Vault, well, trunk interior and gorge share one space |
| One volume control | Sound is on, quiet or off | Players cannot balance music, voice and effects |
| Flat fills | Plain brown beside pits and below ground (Chapters 1, 2, Water Stairs) | The painting stops and the level geometry shows |
| Flat set pieces | Chapter 6 dawn sky and heart bud, Chapter 5 memory wall, the grey lake | The biggest story objects are less painted than the grass around them |
| Repetition | The same foreground root strokes and dark leaf silhouettes recur across chapters | Places blur together |
| Painted trunk animals compete | Bright white deer, birds and fish repeat at full contrast | They draw the eye away from her and the path |

### Current sound inventory

- One autoload, `game/src/sound.gd`, with a Master bus and a World bus.
- About 21 MB of Ogg: synthesised effects and beds (`art/studio/sound.py`), four songs made with ElevenLabs Music v2.5, and one ElevenLabs storyteller voice.
- Project records say 17 of the spoken lines came from a free ElevenLabs plan and are not cleared for sale.
- A Godot crash was seen four times when a playing sound’s volume changes as another starts or ends. A fix exists in commit `e06ea2c` but was reverted with other work. It should be restored before any audio expansion.

## 2. Chapter-by-chapter opportunities

Chapters 1, 2 and 3 deserve the first pass: every player meets 1, and 2 and 3 hold the biggest water, weather and chase sequences. Positions are world x from the scripts.

### Chapter 1: The Fading Bloom (High)

| Category | Audit and proposal |
| --- | --- |
| Existing direction | Golden woodland, then a pale fading grove, a chase, an amber vault, a chasm and the bare Mahua. Moods change colour, zoom and lift along the path |
| Visual opportunities | Paint the plain fills beside pits and in the vault; vary the repeated foreground roots; give the vault its own foreground |
| Environmental animation | Deer grazes and lifts its head; vault moss drips; bare Mahua twigs tremble; birds leave the grove before the Fade arrives (7200 to 9240) |
| Lighting | Shafts in the grove die one by one as the pale sets in; the two vault lamps spill warm light on moss and stone; the Mahua’s brief life warms the whole frame |
| Camera | Short pull-back the first time the scarf opens over the gully (2480); a slow widening on the chasm edge (17990); a longer approach to the tree (19320) |
| Ambient audio | Woodland birds and leaves; near-silence and dry wind in the grove; vault drips and stone air; chasm updraft |
| SFX | Steps on moss, log wood and bough; mushroom cap; stone drag; root bridge growing; deer hooves in leaf litter |
| Music | None while walking. A single low held tone as the bare Mahua remembers, gone with its colour |
| Cinematic moments | Scarf wakes; first silence in the grove; the Fade appears; the petal falls |

### Chapter 2: The River’s Memory (High)

| Category | Audit and proposal |
| --- | --- |
| Existing direction | Morning bank, dark gorge with a glowing fish, a painted well, grey lake, river stone, flood ride, falls, still water |
| Visual opportunities | The grey lake and deep water read flat: add drifting silt, light bands and near reeds. Break up the solid sides of the well |
| Environmental animation | Reeds lean with the current; lily pads rock when she lands; kingfisher dives; turtles bubble before diving |
| Lighting | Caustics are present; add a beam that follows the old fish; let the river’s return sweep colour and light downstream |
| Camera | Hold wider on the old fish’s first appearance (3300); ease out at the top of the well; lead further ahead on the log |
| Ambient audio | Bank water lapping; muffled gorge with deep resonance; well drips with long reverb; rapids; a falls sound placed at the falls |
| SFX | Wading and swim strokes; the fish’s slow call; lotus opening; log knocks and cracks; turtle dive; heart-open cue for the Choked Root |
| Music | The flood song stays. Split it into layers so it thins when she is in the water and returns on the log |
| Cinematic moments | River returns (11360); the drop at the falls; the still water showing the tree |

### Chapter 3: The Bamboo Realm (High)

| Category | Audit and proposal |
| --- | --- |
| Existing direction | Bright green grove, chasm, storm and rain, night ride on the deer, Pale Moth, dawn |
| Visual opportunities | Bamboo planes read as a wall of equal stems: vary height, spacing and lean; add near canes that whip past on the ride |
| Environmental animation | Canes bow with gusts and after a swing; leaves stream during the storm; rain splashes on decks |
| Lighting | Lightning briefly silhouettes the bamboo (respect the existing flash setting); moth wings cast pale light; dawn travels cane to cane |
| Camera | Ride already leads far ahead: add a small zoom-out at full gallop and hold the gorge leap a beat longer |
| Ambient audio | Hollow bamboo wind, cane clacks, high leaf hiss; rain on leaves; thunder near and far |
| SFX | Bamboo creak and twang (positional); splinter whistle; deer hooves on earth and wood; moth wingbeats |
| Music | Ride song stays; duck it for thunder. Dawn: bamboo tones in the title song’s notes |
| Cinematic moments | First bowing bamboo; mounting the deer; gorge leap; patterns returning after the moth |

### Chapter 4: The Spirit Woods (Medium)

| Category | Audit and proposal |
| --- | --- |
| Existing direction | Dusk, night lit by fireflies and moonlight, a run across the stars, the quiet, Baghdev, first light |
| Visual opportunities | The mauve dusk and the night need stronger contrast between lit and unlit; shade creatures read as black cut-outs, so give them a soft moving edge |
| Environmental animation | Moonflowers breathe; moths gather at her light; eyes blink far off before shades arrive |
| Lighting | Already the strongest system. Add a faint warm spill from her fireflies onto nearby leaves |
| Camera | Draw out slowly at the start of the sky road (15120). Leave the approved framing of the quiet and Baghdev alone |
| Ambient audio | Crickets, frogs, a distant nightjar or owl; high thin wind on the sky road |
| SFX | Firefly shimmer as they gather and leave; shade whisper that pans; moonflower turning on its stem |
| Music | Nothing new before Baghdev. His scene stays silent, footsteps included, per the approved rules |
| Cinematic moments | Light leaving in the wind; first moonflower chain; the sky road |

### Chapter 5: The Lost Patterns (Medium)

| Category | Audit and proposal |
| --- | --- |
| Existing direction | Teal forest over a ruined settlement; a memory that restores the place for 6.5 s; the Watcher; a chase; the wall |
| Visual opportunities | The memory wall at 23800 is a flat brown field: paint plaster texture, cracks and old pigment before the patterns grow |
| Environmental animation | On remembering, dust falls upward, cloth and smoke appear, water ripples into the tank; all leave again |
| Lighting | Warm afternoon light in the remembered time against cool present light; the Watcher’s eye casts a narrow searching beam |
| Camera | Keep the Watcher fully in frame; a small push-in when she first remembers |
| Ambient audio | Two versions of each place: ruin (wind through gaps) and remembered (grinding, pots, distant voices without words) |
| SFX | Memory in and out; rubble becoming wall; Watcher’s wooden joints, placed at its legs |
| Music | Village dance, far off, already plays in memory: low-pass it so it sounds through time |
| Cinematic moments | First remembering; the sapling becoming a great tree; patterns returning to the wall |

### Chapter 6: The Heart of the Mahua (Medium)

| Category | Audit and proposal |
| --- | --- |
| Existing direction | Blue last night, roots, trunk interior in amber, a climb with the grey rising, bloom and morning |
| Visual opportunities | Highest payoff, weakest paint: the dawn sky, the grey heart bud and the plain trunk walls need the same dabbed detail as the ground |
| Environmental animation | Veins pulse toward the heart; root walls swell with each breath; blossom opens branch by branch, then flowers fall |
| Lighting | Light inside the trunk grows with each bud; dawn spreads from the crown down |
| Camera | Tilt up during the climb; the existing slow pull-back at the bloom, extended slightly |
| Ambient audio | A very low wooden breathing inside the trunk; dawn birds return one species at a time |
| SFX | Sap rushing along veins; bud opening; heart opening; the grey’s dry rush |
| Music | Keep the petal moment nearly empty: hum and knock only. Title song finishes its last note here, as the scene notes intend |
| Cinematic moments | Heart opens; letting the petal go; bloom |

### Side levels (Low to Medium)

| Level | Most useful additions |
| --- | --- |
| Water Stairs | Each pool’s water gets its own pitch and position, so players hear where the water went; paint the plain pit fills |
| Night Garden | A soft hum from each light bowl, positional, so the light left behind can be heard |
| Stepped Well | Echo that lengthens with depth; water level audible as it rises; people at the water, without words |

## 3. Top 20 visual enhancements

The best value is in finishing what is already painted, not adding effect layers. Tier: Q = quick win, M = medium, A = advanced. Effort is relative: S is a tweak in one system, M is new behaviour or a few new paintings, L is new systems or art across chapters. Every item also needs a playtest.

| ID | Enhancement | Impact | Tier / Complexity / Effort | Depends on | Priority | Reference |
| --- | --- | --- | --- | --- | --- | --- |
| V1 | Paint pit sides, under-ground fills and well walls | Removes the most visible seams | Q / Low / M | art/studio chapter files | High | Ori hand-paints every surface |
| V2 | Paint Chapter 6 sky, heart bud, trunk walls and Chapter 5 wall | Climax looks as rich as the path | M / Low / L | art pipeline | High | [Art direction rule: never a gradient](https://github.com/lordsaiyan1706/the-last-mahua-tree/blob/main/docs/ART_DIRECTION.md) |
| V3 | Vary foreground roots and lens leaves per chapter | Each place gets an identity | M / Low / M | art pipeline | High | Planet of Lana, Neva |
| V4 | Tone down painted trunk animals, then let them brighten as colour returns | She reads first; painting becomes storytelling | Q / Low / S | life\_map in depth shader | High | Gris gains colour with progress |
| V5 | Falling Mahua flowers, rare while faded, plentiful near the tree and at the bloom | Ties the whole game to its title | Q / Low / S | existing petal art, particles | High | [Godot particles](https://docs.godotengine.org/en/stable/classes/class_cpuparticles2d.html) |
| V6 | One shared wind: gusts move sway, leaves, pollen, canes and audio together | The forest breathes as one | M / Medium / M | a global shader value, sound.gd | High | Ghost-of-wind idea; own design |
| V7 | Camera zones: authored framing for arrivals, edges and large objects, without locking control | Composed shots during play | M / Medium / M | mood() already carries zoom and lift | High | Inside, Planet of Lana |
| V8 | Arrival beat: first entry to a place widens the view for 2 to 3 s | New environments register | Q / Low / S | V7 or current focus code | High | Gris, Neva |
| V9 | Wildlife reactions: birds burst from grass, deer lifts head, langur turns, fish scatter | Inhabited forest | M / Low / M | gentle.gd, bird.gd, deer.gd | High | Ori, Lana |
| V10 | Surface response: moss puffs, leaf scatter, water rings, wood flecks | Ground feels physical | Q / Low / S | surface tags (A1) | Medium | Gris |
| V11 | Interaction ripple: plants and water stir where she strikes, rushes or blooms | Actions touch the world | Q / Low / S | existing thump shader value | Medium | current landing ring |
| V12 | Per-chapter colour grade eased with mood: exposure, saturation, warmth | Clear emotional arc | Q / Low / S | Environment adjustments | Medium | Gris, Neva |
| V13 | Low drifting mist bands in gullies, grove and dawn | Depth without blur | Q / Low / S | mist shader, air setting | Medium | Limbo |
| V14 | Distant life planes: far birds, a passing herd, swaying crowns | Scale and distance | M / Low / M | existing watcher and layer code | Medium | Inside |
| V15 | Cane and canopy variety in Chapter 3, with near canes during the ride | Speed and depth | M / Low / M | chapter3 art | Medium | Lana chase framing |
| V16 | Water polish: silt, bubbles trails, splash sheets at falls, foam where logs hit | Chapter 2 showpiece lands harder | M / Medium / M | water shader | Medium | Lana, Neva |
| V17 | Soft moving edge and drips of dark on shades and the Fade’s fallen trees | Threat feels alive | M / Medium / M | fade shader | Medium | Limbo, Inside |
| V18 | Match cuts in and out of story scenes: a petal, a flower or her light carries the eye | Scenes feel directed | M / Medium / M | cinema.gd | Medium | Inside |
| V19 | A few small lights (PointLight2D) with normal-like painted light maps on the heart and lamps only | Volume at key objects | A / High / L | performance test first | Low | [Godot 2D lights](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html), [Ori light maps](https://www.thegamer.com/ori-and-the-will-of-the-wisps-artists-hand-painted-30000-light-maps/) |
| V20 | Blossom wave finale: every plane flowers in turn, birds and light follow | The ending’s memory | A / Medium / L | V2, V5, V14 | High | Gris colour restorations |

Not recommended: full-screen blur or depth of field, stronger bloom, film grain, chromatic aberration, or converting the painted lighting to dynamic lights. They cost frames or fight the gouache style.

## 4. Top 20 audio enhancements

Surfaces, places and mix control come before new material. Tiers and effort as in section 3.

| ID | Enhancement | Impact | Tier / Complexity / Effort | Depends on | Priority | Reference |
| --- | --- | --- | --- | --- | --- | --- |
| A0 | Fix the mixer crash risk first (see section 6) | Nothing else is safe without it | Q / Medium / S | commit e06ea2c | Blocker | [Godot issue 124217](https://github.com/godotengine/godot/issues/124217) |
| A1 | Surface-aware footsteps and landings | The single biggest gain in weight | M / Medium / M | surface tags on ground | High | Limbo, Gris |
| A2 | Separate Music, Ambience, SFX, Voice buses and four sliders | Players and mixing gain control | Q / Low / S | menu page | High | [Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html) |
| A3 | Listening pass and loudness targets for every file | Fixes balance nobody has heard | Q / Low / M | your ears | High | known issue |
| A4 | Positional emitters: falls, rapids, lamps, fish, foes, animals | The world has a shape to the ear | M / Medium / M | A0 | High | [AudioStreamPlayer2D](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer2d.html) |
| A5 | Recorded-quality ambience layers per biome, replacing noise beds | Each place has an acoustic identity | M / Low / M | section 5 | High | Ori, Limbo |
| A6 | One-off details scattered around the listener: twig, drip, wing, cane clack | No audible loop | M / Low / M | A4 | High | Inside |
| A7 | Distinct cues in place of the reused “wake”, “grow”, “flower” | Each discovery is memorable | M / Low / M | section 5 | High | Gris |
| A8 | Wildlife voices tied to the visible animal | Animals stop being decoration | M / Medium / M | A4, V9 | High | Ori |
| A9 | Reverb zones: vault, gorge, well, hollow, trunk | Caves feel like caves | Q / Low / S | A2 | High | [AudioEffectReverb](https://docs.godotengine.org/en/stable/classes/class_audioeffectreverb.html) |
| A10 | Variation by stream randomizer: no repeats, small pitch and volume spread | Less repetition | Q / Low / S | more takes | Medium | [AudioStreamRandomizer](https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html) |
| A11 | Priority and limits per sound family | No pile-ups in fights | Q / Medium / S | sound.gd | Medium | round-robin of 24 today |
| A12 | Ducking for major cues: thunder, heart opening, bloom | Big moments have room | Q / Low / S | A2 | Medium | existing storyteller duck |
| A13 | Character foley: cloth, basket, breath after a run, landing effort without words | She feels present | M / Low / M | A1 | Medium | Inside breathing |
| A14 | Weather layers: rain on leaves and wood, near and far thunder, gust swells | The storm has depth | M / Low / S | V6 | Medium | Chapter 3 |
| A15 | Water states: wade, stroke, dive, surface, underwater bed | Swimming feels wet | M / Low / M | water signals exist | Medium | Lana |
| A16 | Silence design: fade beds before reveals | Reveals carry weight | Q / Low / S | existing hush code | High | Limbo, Baghdev scene |
| A17 | A small leitmotif family: knock, tune, one note per wisdom learned | Story is heard, never explained | M / Medium / M | story rules | High | Gris, Lana |
| A18 | Layered music for rides and finale (synchronised stems) | Music follows play | A / High / L | stems from new takes | Medium | [AudioStreamSynchronized](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html) |
| A19 | Wordless human harmonics, very sparse, in Chapters 5 and 6 | Human presence and loss | M / Medium / M | cultural review | Medium | project rules |
| A20 | Commissioned Gond musicians and storyteller | Authenticity no generator can give | A / High / L | budget, consent, credit | High before release | [Gond art and GI tag](https://india.mongabay.com/2024/03/converting-folklores-to-fine-art/) |

One rule protects the story: the brush knock (two quick, one after a breath) must stay unique. No bird, drip, footstep or puzzle cue may copy that rhythm.

## 5. ElevenLabs tools, workflow and sound identity

Use Sound Effects v3 for ambience, foley and creatures, and keep the code-built music and cues that already carry the story. Nothing was generated for this research.

### Which tool for what

| Need | Tool | Notes |
| --- | --- | --- |
| Ambience, foley, creatures, weather, impacts | [Sound Effects v3](https://elevenlabs.io/docs/api-reference/text-to-sound-effects/convert) | 0.5 to 30 s, loop option, prompt up to 450 characters. v2 is removed on 1 March 2027 |
| New song layers, if wanted | [Music v2.5](https://elevenlabs.io/music-terms) | 3 to 600 s, instrumental option. Check the licence first |
| Storyteller | Existing voice, eleven\_v4 | Keep the voice unaltered, as the project rule says |
| Footsteps that must match exactly, leitmotif, knock | Recorded foley or the Python kit | Precise rhythm and pitch are hard to prompt |
| Traditional music | Human musicians | See the identity notes below |

### Licence and budget checks before generating

- The account is on Starter, with about 20,950 of 32,706 credits left when checked.
- [Pricing](https://elevenlabs.io/pricing) lists a commercial licence on Starter. Sound effects cost 40 credits per second with a set length, or 200 per automatic-length generation.
- The [sound effects terms](https://elevenlabs.io/sound-effects-terms) allow use inside games. They do not allow selling the sounds on their own.
- The [music terms](https://elevenlabs.io/music-terms) mark Starter “For Individual Use Only”. Confirm this covers your studio before any new music ships.
- The 17 voice lines made on the free plan are not cleared for sale. Re-record them on a paid plan.
- Read the main Terms of Service and Prohibited Use Policy; this research did not.

### Workflow

1. Write one short, concrete prompt per sound. Name the source, surface, distance and space, not the mood.
2. Generate two or three takes, at prompt influence 0.3 to 0.6.
3. Trim, remove rumble, set loudness, and test each loop seam in the game.
4. Export WAV for short effects and Ogg or MP3 for long loops.
5. Log prompt, model, date, plan and file name in a sound register, so rights are provable.

Budget: a Chapter 1 pilot is about 158 seconds of audio. Two takes cost about 12,600 credits, leaving about 8,300 for retries and voice. The full catalogue is about 620 seconds, or 25,000 credits per single take.

### Sound catalogue

Key: EL = Sound Effects v3, Py = existing Python kit, Pos = positional, Glob = global.

| Sound and character | Where | Tool | Type and length | Space | Mix behaviour |
| --- | --- | --- | --- | --- | --- |
| Steps on moss and soil: soft, dull | Forest ground, all chapters | EL or foley | 6 to 8 one-shots, under 0.5 s | Pos at her | Under music and voice |
| Steps in dry leaves: crisp | Grove, ruins | EL or foley | 6 to 8 one-shots | Pos | Same family limit as above |
| Steps on log and bough: hollow knock | Logs, bamboo decks, trunk | EL | 6 one-shots | Pos | Never in the brush-knock rhythm |
| Steps on stone: short, gritty | Vault, well, stairs, wall | EL | 6 one-shots | Pos | Takes zone reverb |
| Steps in shallow water: small splash | Banks, gorge | EL | 6 one-shots | Pos | Replaces ground step |
| Landings: weight and debris | Each surface | EL | 2 per surface, 0.5 to 1 s | Pos | Priority over steps |
| Cloth, basket, breath: close and quiet | Jump, long run, climb | EL or foley | One-shots 0.5 to 2 s | Pos | Very low; rate limited |
| Woodland air: leaves, distant small birds | Ch1 start, Ch2 bank | EL | Loop 30 s | Glob | Crossfade by zone |
| Fading grove: thin dry wind | Ch1 7200 on | EL | Loop 30 s | Glob | Birds drop out as it fades in |
| Cave air and far drips | Vault, hollow | EL | Loop 30 s | Glob | With reverb zone |
| Gorge and chasm updraft: deep, hollow | Ch1, Ch2, Ch3 | EL | Loop 30 s | Glob | Ducks for calls |
| River bank lapping | Ch2 | EL | Loop 20 s | Pos along bank | Under flood song |
| Rapids and falls: broadband rush | Ch2 | EL | Loops 20 s | Pos at source | Low-passed under water |
| Bamboo wind: leaf hiss, hollow tones | Ch3 | EL | Loop 30 s | Glob | Gusts follow the wind value |
| Rain on leaves and wood | Ch3 storm | EL | Loop 30 s | Glob | Thunder ducks it slightly |
| Night insects and frogs | Ch4, Night Garden | EL | Loop 30 s | Glob | Stops dead at the quiet |
| High star wind: thin, airy | Ch4 sky road | EL | Loop 30 s | Glob | Alone with her steps |
| Ruin wind through gaps | Ch5 present | EL | Loop 30 s | Glob | Swaps with the next layer |
| Remembered village: grinding, pots, work | Ch5 memory | EL | Loop 20 s | Glob | Fades with the 6.5 s memory |
| Trunk breathing: slow wood creak | Ch6 | EL or Py | Loop 30 s | Glob | Very low bed |
| Cane clack, twig, drip, falling leaf | Matching biomes | EL | Sets of 4, 0.5 to 2 s | Pos, random | Sparse, never overlapping |
| Dawn birds, several species | Ch1 end, Ch4 and Ch6 dawns | EL or field recordings | One-shots 1 to 4 s | Pos | Added one by one |
| Owl or nightjar, far | Ch4 | EL | One-shot 3 s | Pos, distant | At most one per 20 s |
| Langur, deer snort, hoof | Visible animals | EL | One-shots 1 to 2 s | Pos | Only when the animal acts |
| Old fish call: low, gentle, long | Ch2 glowing fish | EL or Py | One-shot 4 s | Pos | Ducks ambience a little |
| Thunder, near and far | Ch3 | EL | 4 one-shots, 4 to 8 s | Glob, panned | Follows flash after a delay |
| Wade, stroke, dive, surface | Water | EL | One-shots 0.5 to 2 s | Pos | Drives underwater filter |
| Lotus unfurling: wet petals, soft tone | Ch2 puzzle | EL plus Py tone | One-shot 3 s | Pos | Replaces generic flower cue |
| Stone drag and settle | Gates, doors | EL | One-shot 2 to 4 s | Pos | Priority cue |
| Root and bridge growth: straining wood | Ch1 bridge, roots | EL | One-shot 3 s | Pos | Replaces generic grow cue |
| Moonflower turning: papery, glassy | Ch4 | Py | One-shot 2 s | Pos | One pitch per flower |
| Remember in and out: reversed air swell | Ch5 | Py | Two one-shots 1.5 s | Glob | Filters the world while active |
| Bud and heart opening: deep wood, then air | Ch6 | EL plus Py | One-shots 2 to 6 s | Pos | Everything ducks first |
| The Fade: dry rush, no roar | Ch1 chase, Ch3 | EL | Loop 10 to 15 s | Pos at its front | Swells with closeness |
| Splinter whistle, moth wings, shade whisper | Ch3, Ch4 | EL | One-shots 1 to 3 s; wing loop | Pos | Warn before the hit |
| Watcher joints: heavy wood creak | Ch5 | EL | 4 one-shots 1 to 2 s | Pos at legs | Under its footsteps |
| Low swell for reveals | Transitions | Py | One-shot 4 to 6 s | Glob | Used rarely |
| Wordless hum, one voice then two | Ch5 wall, Ch6 | Singer preferred, else EL | One-shots 5 to 10 s | Pos or Glob | Only over near-silence |

Do not add sound or light to Baghdev without asking the lead first.

### A Gond-inspired identity, labelled honestly

| Documented reference | Creative interpretation for this game |
| --- | --- |
| [Folkways FW 4028 notes](https://folkways-media.si.edu/docs/folkways/artwork/FW04028.pdf), cited in the repo: evening songs slow, barely metered, narrow range, downward slides, overlapping answering groups | Keep the existing Dorian, narrow-range tunes; let one voice or flute answer another across the stereo field |
| Six-pulse drum patterns (mandar) in the same notes; [ARCE and ICHCAP handbook](https://archive.unesco-ichcap.org/eng/ek/sub2017_2/pdf_file/handbook_cd7.pdf) lists mandar, timki, manjira in a Karma dance | Six-pulse hand drum for rides only. Describe it in prompts by material, not as a named tradition |
| [Pardhan bana](https://www2.oberlin.edu/faculty/rknight/pardhan.htm), a sacred three-string fiddle | Do not generate, sample or imitate it |
| None: the items in this row are design choices | Bamboo wind, struck wood, clay pot, bells, breath and humming as the game’s own palette |

Never call generated audio Gondi music or a recording. Credit it as original music “inspired by” published references. For release, pay and credit Gond musicians and a cultural reviewer, with written consent.

## 6. Godot implementation research

Fix the mixer first: more voices, especially positional ones, raise the chance of a known engine crash. This is from documentation and code reading, not from trials.

### The crash risk

[Godot issue 124217](https://github.com/godotengine/godot/issues/124217) was open when checked and affects 4.6 to 4.8, including 4.7.2. The audio thread can read freed playback data. Two things trigger it: writing volume\_db on a playing sound, which sound.gd does every frame, and a playing AudioStreamPlayer2D re-panning.

- Restore commit e06ea2c, reverted along with the loading walls. It fades each bed on its own bus and adds a sound test.
- Stress test on Windows before adding sounds. The reports are from desktop, not Android.
- For positional sound, prefer a small pool of emitter buses with panner and amplify effects, driven by script.
- A second option is wrapping changes in AudioServer.lock and unlock once a frame. Its cost on phones is unmeasured.

### Audio design

| Topic | Recommendation | Impact / Complexity / Effort / Priority | Depends on | Reference |
| --- | --- | --- | --- | --- |
| Buses | Master, Music, Ambience (near, far), SFX (player, world, puzzle), Voice | Control and balance / Low / S / High | crash fix | [Audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html) |
| Ambient layers | Per zone: one base bed, one detail bed, random one-offs | Living air / Medium / M / High | new loops | existing beds code |
| Positional sources | Emitter pool of about 8 to 12; distance sets gain, screen x sets pan, low-pass far ones | Depth / Medium / M / High | crash fix | [AudioStreamPlayer2D](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer2d.html) if proven stable |
| Reverb | AudioEffectReverb on buses, switched by zone rectangles. 2D has no per-area reverb send | Spaces feel distinct / Low / S / High | buses | [AudioEffectReverb](https://docs.godotengine.org/en/stable/classes/class_audioeffectreverb.html) |
| Crossfades | Equal-power fades on bus gain over 2 to 4 s at zone edges | No audible cuts / Low / S / High | buses | crash fix pattern |
| Music transitions | AudioStreamInteractive for bar-aligned changes; needs BPM set on import | Musical changes / Medium / M / Low | new takes | [docs](https://docs.godotengine.org/en/stable/classes/class_audiostreaminteractive.html) |
| Adaptive layers | AudioStreamSynchronized stems raised by speed, danger or colour returned | Music follows play / High / L / Medium | stems | [docs](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html) |
| Ducking | Scripted bus gain for voice, thunder and reveals | Key cues land / Low / S / Medium | buses | current storyteller duck |
| Repetition | Randomizer with no-repeat, pitch within one semitone, random gaps | No loops heard / Low / S / Medium | takes | [docs](https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html) |
| Overlap and priority | Order: voice, puzzle cue, threat, player, wildlife, detail. Cap each family; steal the lowest | Clarity / Medium / S / Medium | voice pool | current 24-voice round-robin |
| Silence | A single call that fades all beds over a set time | Weight / Low / S / High | buses | existing hush |

Web builds default to sample playback, which drops bus effects such as reverb. Decide whether web matters before relying on them.

### Visual systems

| Technique | Approach in this project | Impact / Complexity / Effort / Priority | Depends on | Reference |
| --- | --- | --- | --- | --- |
| Shared wind | A global shader uniform read by sway and particles, and by audio | Cohesion / Medium / M / High | sway.gdshader | [Global uniforms](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html) |
| Surface tags | Metadata on each ground body, read at step and landing | Sound and dust match ground / Medium / M / High | chapter scripts | current \_step and \_touchdown |
| Camera zones | Data rectangles giving zoom, lift and lead, eased like mood | Composed framing / Medium / M / High | world.gd mood | Camera2D |
| Beat helper | One function for hold, pan, return and skip, used by all moments | Consistent direction / Medium / M / High | chapter.gd \_moment | [Tween](https://docs.godotengine.org/en/stable/classes/class_tween.html) |
| Light shafts and pools | Extend the current additive sprites and rays shader | Mood / Low / S / Medium | existing | cheaper than 2D lights |
| Real 2D lights | PointLight2D at two or three key objects only | Volume / High / L / Low | device profiling | [2D lights](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) |

## 7. Cinematic moments worth creating

Most should keep control with the player: change framing, sound and light while they keep walking. Only three below hold her, each briefly and skippably.

| Moment | What happens | Control, length | Impact | Complexity / Effort | Depends on | Priority | Reference |
| --- | --- | --- | --- | --- | --- | --- | --- |
| M1 First silence (Ch1 grove) | Birds stop one by one, wind thins, one shaft goes out | Keeps control, 8 s | The threat is felt before seen | Low / S | ambience layers | High | Limbo |
| M2 The Fade arrives (Ch1) | Birds burst past her, ground sound drains, frame widens | Keeps control, 4 s | Chase starts with dread | Medium / M | V9, beat helper | High | Inside |
| M3 Vault opens (Ch1, Ch6 hollow) | Reverb opens, lamps warm, camera eases out | Keeps control, 4 s | Sense of age | Low / S | reverb zones | High | Ori |
| M4 The old fish (Ch2) | Water quiets, long low call, its light passes beneath | Keeps control, 6 s | Wonder and company | Medium / M | positional audio | High | Gris |
| M5 River returns (Ch2) | Rumble approaches from off screen, then colour, water, birds | Held, 5 s | The chapter’s reward | Medium / M | V12, V16 | High | Gris |
| M6 The still water (Ch2) | Every bed fades; the reflection shows the tree | Keeps control, 6 s | Revelation | Low / S | silence call | High | The Last Campfire pacing |
| M7 Gorge leap (Ch3) | Hooves stop, wind only, a longer beat in the air, hooves land | Ride continues, 2 s | Breath held | Low / S | slow time exists | High | Planet of Lana |
| M8 Moth freed (Ch3) | Patterns return cane by cane as birds join | Held, 6 s | Relief | Medium / M | V6 | Medium | Neva |
| M9 First moonflower chain (Ch4) | Each flower sings its pitch and lights the next | Keeps control, 5 s | Puzzle becomes music | Low / S | pitched cues | Medium | Gris |
| M10 Sky road (Ch4) | All ground sound falls away; only steps of light and thin wind | Keeps control | Awe | Low / S | new bed | Medium | Ori |
| M11 First remembering (Ch5) | Ruin sound turns into village sound as walls return | Keeps control, 6.5 s | Loss made concrete | Medium / M | two ambience sets | High | own design |
| M12 Watcher’s eye (Ch5) | Creak, then stillness, then its beam sweeps | Keeps control | Tension without speed | Medium / M | positional audio | Medium | Inside |
| M13 Heart opens (Ch6) | Silence, one breath of wood, light up the trunk | Held, 5 s | Climax | Medium / M | beat helper, V2 | High | Ori |
| M14 Bloom (Ch6) | Blossom wave across planes, birds return species by species, title tune resolves | Existing held scene | The payoff | Medium / L | V20 | High | Gris |

Keep unchanged: the petal story is never explained, Baghdev stays silent and still, and music does not play while she walks.

## 8. Reference games and techniques

The shared lesson is restraint: each game picks a few signals and ties them to what the player does. Claims marked “observation” are general knowledge of the game, not sourced; other sources are interviews or secondary write-ups.

| Game | Alive environments | Memorable sound | Effective moments | Take for this game |
| --- | --- | --- | --- | --- |
| [GRIS](https://medium.com/@rubenrincon/gris-eng-873e9a3fa374) | Colour returns as play advances (observation) | Music [developed with the play](https://theaverageviewer.home.blog/2019/01/03/an-interview-with-berlinist-the-genius-behind-the-music-of-gris/), gaining layers | Wide, small figure, held shots (observation) | Tie colour and layers to restored places |
| [Neva](https://gamerant.com/neva-interview-gris-art-differences/) | Seasons change the same world (observation) | Deliberately subtle sound so nothing stands out | A companion’s reactions carry feeling (observation) | Keep cues soft; let animals react |
| [Ori and the Blind Forest](https://polycount.com/discussion/135747/ori-and-the-blind-forest/p3) | Hand-painted planes with true parallax, hand-painted light, silhouettes ([art notes](https://sketchfab.com/blogs/community/art-spotlight-ori/)) | Themes return for characters (observation) | Camera pulls back for large places (observation) | Depth and authored framing |
| [Ori and the Will of the Wisps](https://www.thegamer.com/ori-and-the-will-of-the-wisps-artists-hand-painted-30000-light-maps/) | Over 30,000 hand-painted light maps | Full orchestral score (observation) | Chases built around music (observation) | Paint light into art instead of computing it |
| [Limbo](https://www.audiokinetic.com/en/blog/interview-with-martin-stig-andersen-composer-and-sound-designer-on-playdeads-limbo/) | Sparse movement in fog (observation) | Avoids game-like audio; blends music and sound, with ambiguity | Silence before danger (observation) | Silence and unexplained sources |
| [Inside](https://en.wikipedia.org/wiki/Playdead) | Background crowds and machines act on their own (observation) | Bone-conducted sound design (the cited page gives no source) | No cuts; play and staging merge (observation) | Stage moments without taking control |
| [Planet of Lana](https://www.lacedrecords.com/blogs/blog/takeshi-furukawa-bet-big-on-bold-melodies-for-planet-of-lana) | Painted vistas with distant events (observation) | Bold melodies, composer and sound designer working closely, music carries a near-wordless story | Scale reveals (observation) | One clear melody where words are absent |
| [The Last Campfire](https://en.wikipedia.org/wiki/The_Last_Campfire) | Small storybook places (observation) | Narrator voices events; [soft piano and violin per area](https://hellogames.bandcamp.com/album/the-last-campfire-soundtrack) | Quiet rest points (observation) | A distinct sound per area around one storyteller |

Do not copy their art styles or music. The painted Gond-inspired surface is already this game’s identity.

## 9. Performance and technical constraints

Real performance is unmeasured, so profile on a mid-range phone before adding anything costly. The only figures come from a software renderer and do not represent a real graphics chip.

| Area | Constraint | Guidance |
| --- | --- | --- |
| Fill and overdraw | Phones use tile-based chips; large see-through layers are expensive ([GPU optimisation](https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html)) | At most one or two full-screen see-through layers; crop mist and shafts to where they show |
| Particles | CPUParticles2D cost processor time; Chapter 4 already runs 11 emitters | Cull off-screen emitters; set a visible particle budget, about 250 as a starting guess |
| Lights | Large 2D lights and shadows are costly; soft shadow filtering most of all | Keep additive sprites; no shadows; trial lights on High and Best only |
| Shaders | Texture reads and screen reads are the dear part; water reads the screen | One screen-reading shader at a time; no full-screen blur |
| Glow | Already on with 2D HDR | Do not raise intensity; test cost of turning it off on Low |
| Textures | Environment art is about 43 to 45 MB on disk; decoded memory is larger | Reuse atlases; compress new large paintings; check memory per chapter |
| Audio memory | Sounds total about 21 MB today | WAV only for short effects, mono where positional; stream long loops |
| Audio processor | Each playing Ogg costs decoding; reverbs cost per bus | [Import guidance](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_audio_samples.html): MP3 is cheaper than Ogg for long loops on mobile. Limit to two reverb buses |
| Loops | MP3 padding can leave a gap | Check every seam in game; prefer Ogg where a seam is heard |
| Settings | Low to Best already exist in graphics.gd | Each new effect joins a setting and has a Low fallback; keep flash and shake settings |

Suggested budget to check in the profiler: 60 frames per second on the Medium setting, with no frame over 25 ms in the chases.

## 10. Prioritised roadmap

Prove the approach on Chapter 1 before spreading it. IDs refer to sections 3, 4 and 7, which hold impact, effort, dependencies and references.

| Phase | Work | Done when |
| --- | --- | --- |
| 0. Foundations | A0 crash fix, A2 buses and sliders, A3 listening pass, licence checks, phone profiling | Stress test passes; you have heard every sound; frame time is known |
| 1. Quick wins | V1, V4, V5, V8, V10, V11, V12, V13; A9, A10, A11, A12, A16; M1, M3, M6, M7, M9, M10 | Chapter 1 and 2 feel different to ear and eye in a playtest |
| 2. Chapter 1 pilot | A1, A5, A6, A7; V3, V6, V7, V9; M2 | You approve one chapter as the quality bar |
| 3. Spread | A4, A8, A13, A14, A15, A17; V2, V14, V15, V16, V17, V18; M4, M5, M8, M11, M12, M13, M14 | Chapters 2 to 6 meet the bar |
| 4. Advanced | V19, V20; A18, A19, A20 | Profiled on phones; cultural review complete |

### By size

| Group | Items |
| --- | --- |
| Quick wins | V1, V4, V5, V8, V10, V11, V12, V13; A0, A2, A3, A9, A10, A11, A12, A16 |
| Medium improvements | V2, V3, V6, V7, V9, V14, V15, V16, V17, V18; A1, A4, A5, A6, A7, A8, A13, A14, A15, A17, A19 |
| Advanced cinematic | V19, V20; A18, A20; the full M14 finale |

### Decisions for you

1. Is ambience made with ElevenLabs acceptable, with music and story cues kept in-house?
2. Is there budget for Gond musicians and a cultural reviewer before release?
3. Does your Starter plan’s music licence cover your studio, or should music wait for another plan?
4. Which devices must run it: phones, desktop, web?

### What this research did not check

The game was not played by hand, no sound was listened to, and motion was judged from code. Judgements come from still renders, scripts and documents. A few positions respawned during capture, so some stretches were seen only through their code.
