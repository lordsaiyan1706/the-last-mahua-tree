# Known Issues

## Limits right now
- Sound was made and measured without anyone hearing it. Balance and character need your ears.
- All ground sounds the same underfoot. No key changing in the settings.
- Nobody has played the slower pace, Chapter 5 or Chapter 6. The automated player finishes all of them; difficulty for a person is a guess.
- The first Android build (0.2) crashed at once: the title scene had been left out of it. Fixed in 0.3, checked with a desktop release build that leaves out the same files. 0.3 opens on the lead's phone. There she looked small and the edges of the map showed; 0.4 comes closer and closes those edges.
- After a `git pull` Godot could hold an older copy of her picture and sew her together wrongly. Fixed; the game now notices.
- Nobody has listened to the new forest sound (mist, tings, far things); it was checked by measurement.
- Chapters 5 and 6 have no cinematic: the story comes first.
- Two lines of the opening and all of the cinematics of Chapters 2 and 4 have no voice yet, only words ([STORY.md](STORY.md)). Their timing was guessed from the length of the lines.
- The new story (28 Dec 2026) has been watched only in stills and by measurement by its maker. Whether the secret can be felt, and is not too plain or too hidden, needs people who have not been told.
- The Water Stairs has been played in part by one person, who got stuck at the third pool; that was changed and has not been played again by a person.
- The Night Garden too has been played only by an automated player.
- The Stepped Well has been played only by an automated player: whether its puzzles are clear, and how long they take a person, is unknown.
- The songs and the storyteller in the game were measured, not listened to, by their maker. The lead has heard the four songs; the voice and the balance in play are still to be heard.
- **Open: Godot can crash (sound thread, signal 11)** if the volume of a playing sound is changed while another sound begins or ends. Seen four times in fast automatic runs, never yet by a player. The cure is written and tested (each background sound turned through its own channel) in commit e06ea2c, `game/src/sound.gd` and `game/tests/sound.gd`; it went out with the painted loading walls when those were taken back.
- Graphics settings: window modes were tried on Linux and Wine only, never on a Mac, a Windows PC or a phone.
- The Lamp Road and The Ridge of Winds have been played only by the automated players, and seen only in film stills. Nobody has listened to their sounds.
- 17 of the 47 spoken lines (opening, Chapter 3) come from a free ElevenLabs plan: record them again on the paid plan before any sale.
- One line, "She already knew it.", is a very soft whisper; it may be lost on a phone speaker. Left as it is on purpose.
- ElevenLabs songs and voice: confirm their licence before a commercial release.
- Chapter 2, the opening and the menus have not been played by a person. Swimming speed, air and the log ride are first guesses.
- Chapter 3 has not been played by a person. The ride's speed, the swings and the Pale Moth are first guesses.
- The deer has nine drawings, so at full gallop it moves less smoothly than she does.
- Combat has only been played by the automated player. Reach, timing and the Choked Root's difficulty are first guesses.
- The village is drawn from written sources, not from visits or photographs I was given; see the open points in VILLAGE_RESEARCH.md.
- Her abilities from Chapter 2 do not carry back into Chapter 1.
- Water draws over a copy of the picture each frame; its cost on your Mac is unmeasured.
- Under water she is animated by turning her whole side-view body; there is no separate front crawl drawing.
- The rebuilt Chapter 1 has been completed only by an automated player. Whether the chase is fun and fair is yours to judge.
- Progress saved in the first version of Chapter 1 starts over.
- **Tested only on Linux with a software renderer.** Not yet run on a Mac or a real graphics card; speed is unmeasured.

- The showpiece in Chapter 2 has been played only by an automated player. Whether it is moving, clear and fair is yours to judge.
- The jump now leaves the ground 0.05 s after the key. Meant to be felt as weight, not delay; `GATHER` in `traveller.gd` sets it.
- Her afraid and cold poses are close to each other when she stands still.

- The living forest (colour, music, songs) has been played only by an automated player. Whether it delights is yours to judge.
- Chapters 3 and 4 have no songs yet.
- Chapter 4 has been played only by an automated player. Whether the moonlight crossing is fair and the moonflowers are clear is yours to judge.
- After an update the game prepares new pictures and sounds itself at the first start ("Preparing the forest"). Tested on Linux with a project left out of date; not yet on a Mac.

## Art to improve
- Rock beside the well is almost black, as everywhere below the ground line.
- The Mahua's painted leaves keep an ink outline while the foliage around has none: deliberate, but worth your eye.
- Leaves on shrubs are large and simple close up.
- In the first version she blends into the Mahua's trunk. In the evolved forest the tree stands in haze behind her; still worth watching at the red ribbon.
- **Speed on a real Mac is unmeasured.** The evolved forest draws many large see-through pictures. If it is not smooth, the shafts and mist layers are the first to thin out.
- She cannot drop into the hollow under the log.
- Some vault moss hangs in straight-topped curtains, and one root end is visibly cut.
- When climbing, her hands hold a point in front of the vine rather than wrapping round it.
- At the top of a vine she hops onto the ledge using her jump; a proper pull-up is not drawn yet.
- The deer switches between nine drawings, so it moves less smoothly than she does.
- The boughs reuse three drawings and hang in the air without a visible trunk.
- Turning round mirrors her, so the staff changes hands.
- From straight ahead or behind, the Traveller's bun shows only as a small rise, so those silhouettes rely on staff, hoops and hem.
- Views turned more than about 20 degrees from profile are drawn separately and cannot be posed by the side-view puppet.
- Baghdev's expressions are subtle by design; below about half size only eye and ears read.
- Faded bark is a colour treatment of the healthy tree; a hand-painted cracked version would be richer.

## Fixed in this session
| Problem | Cause |
|---|---|
| Arm snapped back when a reach ended | its timer was cleared while the pose was still fading out |
| Scene far too dark | shaders multiplied the texture by itself |
| Saved screenshots darker than the window | HDR 2D is linear; conversion added |
| Stair-stepped edges on rotated parts | nearest-pixel sampling when compositing |
