# Making The Last Mahua Tree a 3 to 4 hour game

Research only. No code, levels or game files were changed. Written 28 December 2026.

**Two parts.** Part 1 (sections 1 to 10) is about length, puzzles and design. Part 2 (P6 to P10, then the deliverables D1 to D8) is about camera, sound, music, animation, art, polish, selling and culture.

**How to read it**
- **Fact**: something a source states, or something I measured.
- **Opinion**: what a designer, critic or player thinks. The name is given.
- **Mine**: my own idea or judgement. Argue with it.
- "Search summary" means I saw it only in a search result, not on the page itself. Check it before relying on it.

---

## 1. One page, in simple words

**Where we are.** The game has six chapters and they all run to the end. An automated player finishes them in **about 16 minutes of game time** by the shortest route, plus about 5 minutes of cutscenes. My guess for a real person's first play is **35 to 70 minutes**. Nobody has measured it.

**Where we want to be.** 180 to 240 minutes. That is roughly three to six times longer.

**The main finding.** We have plenty of ideas. We use most of them **once**. The pattern stone that grows a bridge, the seed lamps, the lotus and water level, bending bamboo, the deer ride, the moonlight, the moonflowers, the sapling that becomes a tree and the weighing pans each appear one time and never come back. The designers I read do the opposite: show an idea safely, make it harder, turn it upside down, then ask the player to prove it ([Hayashida](https://www.gamedeveloper.com/design/the-secret-to-i-mario-i-level-design)).

**So the cheapest good length is depth, not more new things.**
1. Use each of our ideas three or four times, each time in a new way.
2. Mix two ideas together late in each chapter.
3. Give a reason to go back: a place that changes, doors that need a later skill.
4. Hide optional things worth finding, with a harder puzzle behind each.
5. Make each chapter a place with a centre and side paths, not one straight line.

**A planning guess for the time (mine, not a promise)**

| Part | Minutes, first play |
|---|---|
| Six chapters, each grown to 22 to 28 minutes | 135 to 170 |
| A Mahua hub and return visits | 25 to 35 |
| Optional paths and secrets | 20 to 35 |
| **Total** | **180 to 240** |

**Do first.** Watch five people play what exists and time them. Every number above rests on a guess until then.

**The biggest risks.**
- Filler: walking, repeating and collecting that teaches nothing.
- Length: this is several times more levels and art than we have now.
- The story is on hold, so structure that depends on it can't be fixed yet.
- A game that borrows Gond art should be made with Gond painters, paid and named.

---

## Update: what changed since Part 1 (read this first)

The game moved on after Part 1 was written, and several of its ideas are now built (`04cf269`, see `LONGER_GAME.md` on the game branch).

- **Three new levels:** the Water Stairs (inside Chapter 2), the Night Garden (inside Chapter 4) and the Stepped Well (between Chapters 5 and 6).
- **Also new:** Gentle journey and help settings, play times, a petal that guides when stuck, a decided story with scenes for every chapter.
- **All nine automated tests passed** on this build. Game time: six chapters about 16.5 minutes, three new levels about 10.8, **total about 27 minutes** (was 16). Cutscenes about 6 minutes.
- **People:** one person has played part of the Water Stairs and got stuck at the third pool. The other new levels have been played only by the automated player.
- **My new guess for a first play: 1 to 2 hours.** Still a guess. "Settings > Help > How long it took" can now replace it.

So sections 2.2 and 2.3, the story question and ideas 35, 36 and 40 describe the earlier build.

**Part 2 in brief**
- The camera, forgiving jumps and layered forest sound are already good.
- The cheapest big gains: footsteps that change with the ground, sound that comes from where things are, separate volume sliders, and showing **every** puzzle result on screen (some are shown now).
- Before any sale: re-record 17 voice lines, confirm licences, disclose AI voice and music.
- Work with paid, credited Gond artists early. Don't imitate the *bana* or epic singing.

---

## 2. Our game today

### 2.1 What I checked, and what I could not

- The real game is on the branch `claude/cool-carson-vqgelh` (commit `6e02239`). **`main` holds only an early movement test**, although its README points to that branch. All numbers here come from that branch.
- I read its docs and ran the six automated chapter tests. **All six passed.**
- I looked at 16 still pictures from the chapters.
- **I did not play by hand.** I can't judge feel, fun, clarity or difficulty.

### 2.2 How long each chapter takes

| Chapter | Automated player (game time) | Cutscene | What it is |
|---|---|---|---|
| 1 The Fading Bloom | 2 min 34 s | 1 min 44 s | run, glide, mushrooms, a chase, two lamps and a gate |
| 2 The River's Memory | 3 min 32 s | 1 min 2 s | swim, staff, lotus puzzle, log ride, boss |
| 3 The Bamboo Realm | 2 min 19 s | 1 min 8 s | double jump, vines, deer ride, moth |
| 4 The Spirit Woods | 2 min 56 s | 1 min 13 s | light, moonflowers, sky road, Baghdev |
| 5 The Lost Patterns | 2 min 59 s | none | past and present, the Watcher |
| 6 Heart of the Mahua | 2 min 4 s | none | breath, weight, memory, the climb |
| **All** | **about 16 min 24 s** | **about 5 min** | |

The game runs at 0.92 speed, so clock time is a little longer (about 17 to 18 minutes). A person gets lost, falls, looks around and fights more slowly, so they take far longer than a program. **How much longer is unmeasured.**

### 2.3 Every mechanic

"Once" means one place only.

| Mechanic | First | Used again | State |
|---|---|---|---|
| Run, jump | Ch1 | all | core |
| Climb vines | Ch1 | Ch2, Ch3 swinging | used |
| Scarf glide | Ch1 | all after | core |
| Warm air updrafts | Ch1 | Ch2, Ch6 (breath) | used, one twist |
| Bouncing mushrooms | Ch1 | Ch2 | fades after Ch2 |
| Chase by the Fade | Ch1 | Ch3, Ch5, Ch6 | used |
| Pattern stone grows a bridge | Ch1 | no | **once** |
| Seed lamps | Ch1 | no | **once** |
| Push a stone | Ch1 | Ch5, Ch6 | little |
| Song trails (timed seeds) | Ch1 (3) | Ch2 (1) | **dropped** |
| Swim, kick, air | Ch2 | Ch5, Ch6 memory water | thin |
| Currents, fish wake | Ch2 | no | **once** |
| Water level puzzle, lotus, sunbeam | Ch2 | no | **once** |
| Flower that rides up water | Ch2 | no | **once** |
| Staff strike and combo | Ch2 | Ch3 | combat |
| River's Way (rush) | Ch2 | rarely required | **nearly dropped** |
| Bloom (charged ring of light) | Ch2 | optional in Ch4 | **nearly dropped** |
| Diving turtles | Ch2 | no | **once** |
| Log ride | Ch2 | no | **once** |
| Choked Root boss | Ch2 | no | once |
| Double jump | Ch3 | all after | core |
| Bend bamboo to launch | Ch3 (2) | no | **once** |
| Strike splinters back | Ch3 | no | **once** |
| Storm gusts, lifts | Ch3 | no | **once** |
| Deer ride and slow leap | Ch3 | no | **once** |
| Pale Moth boss | Ch3 | no | once |
| Fireflies make boughs solid | Ch4 | no | **once** |
| Walking moonlight beams | Ch4 | no | **once** |
| Moonflower mirrors | Ch4 | no | **once** |
| Send your light ahead | Ch4 (2 uses) | no | **once** |
| Sky road of light steps | Ch4 | no | **once** |
| Baghdev: be still, follow | Ch4 | no | once, rightly |
| Remember (past and present) | Ch5 | Ch6 | strongest idea we have |
| Sapling tended then, tree now | Ch5 | no | **once** |
| Watcher stealth | Ch5 | no (seen earlier) | **once** |
| Weighing pans | Ch6 | no | **once** |
| Breath rhythm | Ch6 | no | once |

**Collectibles.** Flowers (35 to 50 a chapter) mend a third of a petal. Feathers (3) only count. Lights (7 or 8) are checkpoints.

**Structure (mine).** Every chapter is one straight line from left to right or upward. Skills from later chapters do not open anything earlier, so there is no reason to go back except to replay.

**Lead's earlier feedback that any plan must respect:** Chapter 1's first version was "very boring"; the game felt too easy; note-tunes under the feet were annoying; sprouting plants were clutter; the first Pale Moth fight was "irritating, worse for needing the bamboo".

---

## 3. What the games teach us

Lengths are rough and come from different kinds of sources.

### Planet of Lana
- **Length:** about [3 to 5 hours](https://sirusgaming.com/planet-of-lana-length-how-long-is-planet-of-lana); [about 3.5](https://escapistmagazine.com/?p=145028).
- **Structure:** a side-scrolling journey with a companion, Mui, who reaches places Lana can't ([Wikipedia](https://en.wikipedia.org/wiki/Planet_of_Lana)).
- **Teaching without words:** a made-up language; emotion by body language. The team first wanted no speech at all ([Wikipedia](https://en.wikipedia.org/wiki/Planet_of_Lana)).
- **Puzzles:** you send and call Mui; Mui opens paths and calms creatures. In the sequel you control the animals directly, and water adds depth and breath ([developers](https://news.xbox.com/en-us/2026/03/03/planet-of-lana-ii-puzzle-design/)).
- **Their method (opinion of Dan Faxe and Christian Enfors, same article):** sketch, walk the team through it, block it out, test early with fresh players inside the rest of the game, and watch for confusion.
- **Pacing, secrets:** I found no detailed source.
- **Story:** told through art, sound and the bond.
- **Disliked:** puzzles that don't grow as you progress (Game Informer) and short length ([Wikipedia](https://en.wikipedia.org/wiki/Planet_of_Lana)); unrefined Mui controls (GamesRadar, same page); [clunky platforming](https://www.cgmagonline.com/review/game/planet-of-lana-xbox-series-x-review).
- **For us:** beautiful is not enough. Puzzles must keep growing.

### INSIDE
- **Length:** [about 3.5 hours](https://www.gamepressure.com/editorials/19-great-one-night-games/inside/zf447).
- **Structure:** one continuous path; hidden rooms off it.
- **Teaching:** almost silent; colour is used sparingly to pick out the player and parts of the scene ([Wikipedia](https://en.wikipedia.org/wiki/Inside_(video_game))). Some puzzles run on sound and sight cues (same).
- **Puzzles:** controlling other bodies; breathing under water arrives partway.
- **Pacing:** death is shown harshly, restart at a near checkpoint.
- **Secrets:** hidden orbs; finding all unlocks a second ending (same).
- **Story:** no explanation; players still argue about it.
- **Disliked (user reviews only):** [short, easy puzzles, divisive ending](https://legacy.prod.metacritic.com/game/pc/inside/user-reviews). Views on the orbs [differ](https://www.trueachievements.com/game/Inside/reviews).
- **For us:** one secret thread across the whole game, with a real reward.

### Limbo
- **Length:** short; price against length was criticised ([Wikipedia](https://en.wikipedia.org/wiki/Limbo_(video_game))).
- **Structure:** one path; forest first, then machines.
- **Teaching:** no tutorial text; death teaches.
- **Puzzles (opinions of designer Jeppe Carlsen, [GDC Europe 2010](https://www.gamedeveloper.com/game-platforms/gdc-europe-i-limbo-i-s-carlsen-on-making-players-your-worst-enemy-and-your-best-friend)):** show the element simply, then trick; a wrong answer should clearly look wrong; "It's very important that the correct solution is fairly easy to execute". A boat-pull failed until it was rebuilt so the player is held there with a visual cue. A bear trap was moved away from the spider after tests.
- **Pacing:** many checkpoints.
- **Secrets:** I did not research them.
- **Story:** a boy looks for a sister; little is said.
- **Disliked:** [the second half](https://www.gamezebo.com/reviews/limbo-review/) as weaker trial and error ([also](https://www.nintendolife.com/reviews/switch-eshop/limbo)).
- **For us:** hard to think of, easy to do. Keep the second half as alive as the first.

### Ori and the Blind Forest
- **Length:** a reviewer says 6 to 9 hours ([Wikipedia](https://en.wikipedia.org/wiki/Ori_and_the_Blind_Forest)); another report says [about 8.5 to 12 for the Definitive Edition](https://www.svg.com/167607/how-long-does-it-take-to-beat-ori-and-the-blind-forest-definitive-edition).
- **Structure:** connected world; new abilities open old places; health and energy to find.
- **Teaching:** each new ability opens ground that needs it.
- **Puzzles:** movement-led; I found no source naming the best.
- **Pacing:** calm exploring broken by escape sequences.
- **Secrets:** cells and upgrades.
- **Story:** a small spirit and a dying forest.
- **Their method:** paper, then blockout, then iterate (said of the [sequel](https://www.gamedeveloper.com/design/q-a-designing-the-gorgeous-metroidvania-i-ori-and-the-will-of-the-wisps-i-)).
- **Disliked:** difficulty spikes in escapes, self-made saves that led to repeated deaths, areas you could not re-enter (fixed later) ([Wikipedia](https://en.wikipedia.org/wiki/Ori_and_the_Blind_Forest)).
- **For us:** never lock a place for good. Don't make saving a resource.

### GRIS
- **Length:** [about 3.5 hours](https://www.pushsquare.com/guides/best-ps4-games-you-can-beat-in-a-day?page=2); some say about 2.
- **Structure:** a **central tower with four areas**, each restoring a colour ([Wikipedia](https://en.wikipedia.org/wiki/Gris)).
- **Teaching:** new powers arrive one at a time; at the start she cannot jump, to say something is wrong.
- **Puzzles (opinion of the maker Mendoza, same page):** "If there's a puzzle you can probably finish it at the second or third try."
- **Pacing:** no fail state.
- **Secrets:** all mementos open a hidden memory scene.
- **Story:** grief told by colour, statues and movement.
- **Disliked:** [too easy](https://medium.com/@shanemarkmoosa/a-measured-critique-of-gris-d5eec19ef527); [beautiful and boring](https://blogs.tuni.fi/playlab/game-reviews/breathtakingly-beautifuland-boring-gris-review/). Others value exactly that calm; its [bosses without death](https://gamesradar.com/no-death-no-stress-the-indie-game-gris-is-taking-an-almost-impossible-approach-to-boss-fights) were praised as bold.
- **For us:** a hub with a visible change for every area finished.

### Little Nightmares
- **Length:** [3 to 6 hours](https://www.gamepressure.com/little-nightmares/games-length/z4e870).
- **Structure:** a series of places inside one great vessel.
- **Teaching:** hide and seek without words; the team avoids the word "stealth" because it suggests power ([Wikipedia](https://en.wikipedia.org/wiki/Little_Nightmares)). I found no maker's source on how they teach.
- **Puzzles:** in the sequel a companion allowed longer puzzles ([Tarsier](https://news.xbox.com/en-us/2021/03/12/little-nightmares-2-interview/)).
- **Pacing:** tension, chase, quiet.
- **Secrets:** side items; I did not research them.
- **Story:** scale and pictures.
- **Disliked:** [judging depth](https://www.slantmagazine.com/games/review/little-nightmares); [short](https://empireonline.com/gaming/reviews/little-nightmares-review) (others praised the shortness); the sequel's [last section ran long](https://GameSpot.com/reviews/little-nightmares-2-review/1900-6417641/).
- **For us:** one huge thing that is always bigger than you (our Watcher) works best with rules you can read.

### Celeste
- **Length:** [about 8 hours](https://www.cbr.com/best-switch-games-you-can-beat-in-one-sitting/).
- **Structure:** eight chapters of single-screen challenges with a checkpoint at each; side branches; harder remixed levels ([Wikipedia](https://en.wikipedia.org/wiki/Celeste_(video_game))).
- **Teaching:** each area's object teaches itself in small rooms.
- **Puzzles:** route puzzles with one small move set.
- **Pacing:** instant retry; the team removed things they judged unfairly hard (same).
- **Secrets:** strawberries, tapes, hearts.
- **Story:** climbing a mountain and anxiety, in play and dialogue.
- **Options:** Assist Mode, added late. Maddy Thorson: "Assist Mode breaks the game... ultimately we want to empower the player... sometimes that means letting go" ([Vice](https://www.vice.com/en/article/celeste-difficulty-assist-mode)).
- **Disliked:** I found little serious criticism in what I read. Its difficulty is not for everyone.
- **For us:** optional hard content for skilled players, assists for others. Both can live in one game.

### Hollow Knight
- **Length:** [about 27 hours](https://www.svg.com/398724/how-long-does-it-take-to-beat-hollow-knight). Far beyond our target.
- **Structure:** large connected areas, many optional ([Wikipedia](https://en.wikipedia.org/wiki/Hollow_Knight)).
- **How it was planned (Team Cherry, [PC Gamer](https://www.pcgamer.com/how-to-design-a-great-metroidvania-map/)):** fix the ability order and main path first, then loosen it; start from a crossroads with areas that return to it.
- **Teaching:** signs are sparse; getting lost is part of it.
- **Puzzles:** mostly navigation and combat.
- **Pacing, secrets:** benches to rest at; many hidden places.
- **Story:** ruins and short talk.
- **Disliked:** difficulty; the map system was their hardest design problem ([Wikipedia](https://en.wikipedia.org/wiki/Hollow_Knight)); [bench spacing](https://epiloguegaming.com/?p=7321) (one opinion).
- **For us:** a small crossroads is enough. Copy the planning order, not the size.

### Braid
- **Length:** [about 5 hours](https://www.gog.com/en/game/braid) (search summary).
- **Structure:** a house with rooms leading to worlds; you may return to any world you visited ([Wikipedia](https://en.wikipedia.org/wiki/Braid_(video_game))).
- **Teaching:** **each world has one time rule.** A green glow marks what ignores time.
- **Puzzles:** puzzle pieces can be left and solved later. Blow hoped a skipped puzzle would become solvable after later ones (same).
- **Pacing:** rewind removes punishment.
- **Secrets:** hidden stars.
- **Story:** text before worlds, plus a final level that turns the meaning round.
- **Opinions of Blow:** "unearned rewards are false and meaningless" ([Wikipedia](https://en.wikipedia.org/wiki/Braid_(video_game))); "I will get rid of fun if it means I can get at something deeper or more complete" ([IndieCade](https://www.gamedeveloper.com/design/indiecade-inside-jonathan-blow-s-puzzle-design-process)).
- **Disliked:** price against length; little reason to replay.
- **For us:** one clear mark for "time does not touch this", and let players skip and return.

### Journey
- **Length:** 2 to 3 hours ([Wikipedia](https://en.wikipedia.org/wiki/Journey_(2012_video_game))).
- **Structure:** a line of areas toward a mountain seen from the start.
- **Teaching:** no words; the landmark says where to go; scarf marks show flight left.
- **Puzzles:** very light.
- **Pacing:** planned as an emotional arc. Jenova Chen wants games to reach feelings others don't ([GDC recap](https://adventuregamers.com/article/designing_journey)). A two-player rock push was dropped because single player was required (same).
- **Secrets:** glowing symbols lengthen the scarf.
- **Story:** wordless play and short picture scenes. Kept genderless and ageless, [not about power](https://www.gamedeveloper.com/audio/video-designing-a-new-emotional-experience-in-i-journey-i-).
- **Disliked:** short and slow for some; others thought the length right ([Wikipedia](https://en.wikipedia.org/wiki/Journey_(2012_video_game))).
- **For us:** always let the player see the Mahua.

### Ico
- **Length:** [six or seven hours](https://gameinformer.com/b/features/archive/2014/09/01/games-to-beat-in-a-day-ico) (Game Informer, search summary).
- **Structure:** one castle, crossed and re-crossed.
- **Teaching:** Yorda cannot climb tall walls, so every room asks "how do we both get across?" Her speech is left untranslated on purpose ([Wikipedia](https://en.wikipedia.org/wiki/Ico)).
- **Puzzles:** praised for letting players work it out (same).
- **Pacing:** quiet; stone benches to save.
- **Secrets:** extras on a second play.
- **Story:** almost wordless.
- **Disliked:** [the companion's behaviour](https://tvtropes.org/pmwiki/pmwiki.php/YMMV/Ico), [camera](https://www.theregister.co.uk/2011/09/30/games_review_ico_and_shadow_of_the_colossus_collection?page=2) and simple combat.
- **For us:** a companion with one clear limit makes puzzles. A companion that is slow or silly makes anger.

### What they share (mine)
- The short ones (2 to 5 hours) are **mostly straight paths**. They are praised for never repeating and blamed for being short or easy.
- The long ones return to places with new skills, or add optional depth.
- Our target of 3 to 4 hours sits between. A straight line with a small hub and optional depth fits it.

---

## 4. What the designers teach us

| Who | What they say (opinion) | For us (mine) |
|---|---|---|
| **Koichi Hayashida** (Mario) | Decide a level's core idea; teach it, complicate it, then "something crazy happens that makes you think about it in a way you weren't expecting", then let the player show mastery ([source](https://www.gamedeveloper.com/design/the-secret-to-i-mario-i-level-design)) | Our four-step pattern for every mechanic |
| **Maddy Thorson** (Celeste) | Let players set their own difficulty ([Vice](https://www.vice.com/en/article/celeste-difficulty-assist-mode)). Talk: [GDC 2017](https://gdcvault.com/play/1024307/Level-Design-Workshop-Designing-Celeste), **not watched** | Assists plus optional challenge |
| **Jonathan Blow** (Braid, The Witness) | Depth over fun when they clash; a player should know at once that something is a puzzle ([source](https://www.gamedeveloper.com/design/indiecade-inside-jonathan-blow-s-puzzle-design-process)) | Give puzzle places a look of their own |
| **Fumito Ueda** (Ico) | Design by subtraction: remove what doesn't serve ([overview](https://en.wikipedia.org/wiki/Fumito_Ueda), [interview](https://www.gamedeveloper.com/game-platforms/q-a-parsing-fumito-ueda-s-creativity)) | Longer must not mean busier |
| **Jenova Chen** (Journey) | Design from the feeling you want ([recap](https://adventuregamers.com/article/designing_journey)) | Name the feeling of each new level first |
| **Harvey Smith** | "It has to be possible to miss some things to make finding them meaningful" ([Nieman Storyboard](https://niemanstoryboard.org/2011/01/14/harvey-smith-on-environmental-storytelling-and-embedding-narrative/)) | Some story must be optional |
| **Matthias Worch and Smith** | Environmental storytelling is "staging player-space with environmental properties that can be interpreted as a meaningful whole, furthering the narrative of the game" ([slides](http://www.worch.com/files/gdc/What_Happened_Here_Web_Notes_Small.pdf), [page](https://www.worch.com/2010/03/11/gdc-2010/)) | Let the player work out what happened |
| **Jeppe Carlsen** (Limbo, INSIDE) | See section 3. In *Cocoon* ([interview](https://gamedeveloper.com/design/the-challenges-of-laying-worlds-upon-worlds-in-puzzle-game-cocoon)): never explain; give each ability sparing use; cut a distracting one; save one twist for the end | Cut what muddies. Save one big combination for Chapter 6 |
| **Faxe and Enfors** (Planet of Lana II) | Deeper puzzles without losing flow; not progressing is fine while the player still has ideas ([source](https://news.xbox.com/en-us/2026/03/03/planet-of-lana-ii-puzzle-design/)) | In tests, watch for running out of ideas, not for being stuck |
| **Team Cherry** | Order first, then loosen ([source](https://www.pcgamer.com/how-to-design-a-great-metroidvania-map/)) | Fix our skill order before drawing a hub |
| **The Game Kitchen** (Blasphemous) | Reusable shortcuts; early areas linear; expect players to explore unlike you planned ([source](https://gamedeveloper.com/design/how-i-blasphemous-i-level-design-iterates-on-classic-metroidvanias)) | Same order for us |

**Disagreements worth knowing**
- **Easy or hard?** Mendoza (GRIS) wants success on the second or third try. Carlsen designs hard, then scales back. Blow will give up fun for depth. GRIS was called too easy; Ori was blamed for spikes. Our lead already said our game is too easy.
- **Death or no death?** GRIS has none. A small study by [Jesper Juul](https://jesperjuul.net/text/fearoffailing/) found players liked feeling responsible for failure, and rated a game lower when they finished without failing (p = 0.06, small sample, weak evidence). We already sit between: quick restart, no penalty.
- **Explain or not?** Blow refused extra hints. Carlsen called having no hint system "not really a fortunate situation".

---

## 5. What the books teach us

**I did not read any of these five books in full.** I used legal author material, publisher pages and reviews. Treat the lines below as partial.

| Book | What I could read | What it teaches | **Not read** |
|---|---|---|---|
| Schell, *The Art of Game Design* | The author's [GDC 2009 slides](https://web.cs.wpi.edu/~rich/courses/imgd4000-d09/lectures/schell-GDC09.pdf) | "A puzzle is nothing but a game with a dominant strategy". "The more iterations, the better the game". Plan interest as a curve. Guide players indirectly: "The illusion of freedom is better than freedom itself" | the book, including its puzzle chapter |
| Koster, *A Theory of Fun* | Author slides ([original](https://www.raphkoster.com/gaming/atof/theoryoffun.pdf), [10 years later](https://www.raphkoster.com/wp-content/uploads/2026/07/Theory-of-Fun-10-Years-Later.pdf)), partly | Fun comes from mastering patterns; a mastered pattern turns boring | the book |
| Swink, *Game Feel* | The author's [article](https://www.gamedeveloper.com/design/principles-of-virtual-sensation); a [review](https://lizengland.com/blog/review-game-feel-by-steve-swink/) | Feel is real-time control in a simulated space, made strong by polish | the book and its measurements |
| Rogers, *Level Up!* | Only the [contents and publisher page](https://www.oreilly.com/library/view/level-up-the/9780470688670) | It covers beat charts and reusing content, and lessons from Disneyland ([origin talk report](https://boingboing.net/2009/03/27/gamedesign-lessons-f.html), not checked) | all of the text |
| Totten, *An Architectural Approach to Level Design* | [Publisher page](https://www.routledge.com/Architectural-Approach-to-Level-Design-Second-edition/Totten/p/book/9781351116305); author excerpts ([one](https://gamedeveloper.com/design/excerpts-from-an-architectural-approach-to-level-design), [two](https://gamedeveloper.com/design/designing-better-levels-through-human-survival-instincts)) | Players rarely look up. Test teaching spaces as plain blocks before art. A safe nook to look out from, then open ground | the book |

For us (mine): a **beat chart** (one line per chapter showing calm, puzzle, danger, wonder by minute) is the cheapest tool here.

---

## 6. The topics

### 6.1 Small teams and length without filler
- **Fact:** the maker of *Animal Well* says the game has 256 encounters and at least 500 were cut ([GamesRadar](https://www.gamesradar.com/au/games/platformer/solo-dev-behind-breakout-metroidvania-hit-animal-well-says-his-game-has-256-encounters-but-he-had-to-cut-at-least-500-of-them-during-development/)).
- **Opinion:** straight-line content is used up fast; reuse stretches it ([How To Market A Game](https://howtomarketagame.com/?p=3075)).
- **Mine:** length that costs little: more uses of a mechanic, combinations, return visits, changed places (flooded, at night, in memory). Length that costs much: new creatures, new art sets, cutscenes.

### 6.2 Teaching, combining and twisting one idea
- **Opinion:** learn, complicate, surprise, master (Hayashida). Wrong answers should look wrong (Carlsen). Show a puzzle to a fresh player inside the whole game (Faxe and Enfors).
- **Mine, our recipe:** (1) safe first try, (2) same thing with a cost, (3) the rule turned round, (4) mixed with an older idea, (5) one optional hard version.

### 6.3 Light and shadow, water, wind, plants, time
- **Light:** true light physics can confuse; *Shady Part of Me* slowed its difficulty curve after puzzles got hard too soon ([makers](https://www.gamedeveloper.com/disciplines/playing-with-light-and-dark-in-the-ambitious-debut-i-shady-part-of-me-i-)). *Morkredd* uses hard shadow edges so there is never doubt ([makers](https://80.lv/articles/morkredd-building-gameplay-with-shadows)). *Schim* moves lamps to move shadows ([makers](https://www.gamedeveloper.com/art/considering-light-and-shadow-in-spirited-platformer-schim)). **For us:** edges of light must be crisp.
- **Water:** Nintendo's Eiji Aonuma regretted the fiddly Water Temple ([report](https://gameinformer.com/b/news/archive/2009/11/29/aonuma-apologizes-for-water-temple), [interview](https://iwataasks.nintendo.com/interviews/3ds/zelda-ocarina-of-time/3/2)); the remake added colour guides. **For us:** changing the water level must be quick, and you must see what changed.
- **Wind:** I found no strong design source. **Mine:** show wind with leaves and grass before it pushes.
- **Plants:** no strong source either. **Mine:** grow in clear stages, and only where it matters (the lead disliked clutter).
- **Time:** *Dishonored 2* lets you look into the other time before going ([makers](https://gamesradar.com/games/stealth/dishonored-2s-best-level-took-inspiration-from-bioshock-2s-time-traveling-story-moment-we-wanted-to-push-that-idea-a-bit-more)). *Titanfall 2*'s time level took two major revisions ([Wikipedia](https://en.wikipedia.org/wiki/Effect_and_Cause)). **For us:** we already show the other time faintly. Time levels are costly; budget for rebuilds.

### 6.4 Animal companions
- **Works (opinions):** a companion that is useful and does not need babysitting ([Agro the horse](https://gamedeveloper.com/design/a-good-companion---balancing-emotions-and-practicality-when-designing-companion-characters)); one that adds puzzle options (Mui, Ico's Yorda).
- **Annoys:** escort missions ([source](https://gamedeveloper.com/design/can-we-fix-escort-mission-game-design-)); taking your resources or control; getting underfoot.
- **Both sides:** *The Last Guardian*'s Trico ignores and delays. [Some call it broken](https://kotaku.com/the-last-guardian-the-kotaku-review-1789666352); [others call it alive](https://gamesradar.com/the-last-guardians-trico-is-the-gamings-perfect-pet-and-a-truly-smart-piece-of-design).
- **Mine:** a companion for us should never die, never block, arrive instantly when called, and have **one** clear job.

### 6.5 Height, hubs, shortcuts, secrets, rewards
- **Fact / opinion:** players rarely look up (Totten), so height needs a pull. Hubs with returning paths (Team Cherry). Shortcuts that stay open (Blasphemous). Collectibles are criticised when they are only counters ([GamesRadar](https://www.gamesradar.com/feathers-orbs-and-shame-how-modern-collectibles-have-failed-us-and-how-they-can-do-better), [Game Developer](https://gamedeveloper.com/design/collectibles-subtraction-by-addition)), though players often enjoy them (second source).
- **Mine:** every secret should give a story picture, a new view or a harder puzzle. Never a number alone. Our feathers give nothing today.

### 6.6 Pacing, difficulty, checkpoints
- **Opinion:** draw the interest curve (Schell). Ask testers if they were bored, if a transition was long, if there was rest after a puzzle (*Shady Part of Me*).
- **Mine:** rhythm per level: arrive, learn, puzzle, breathe, twist, danger, wonder. Put a checkpoint before every puzzle and inside every chase. Never make a player redo a solved puzzle.

### 6.7 Story through places, objects, murals
- **Opinion:** let players pull the story as they explore, not only have it pushed at them (Smith). Staged spaces that read as cause and effect (Worch and Smith).
- **Mine:** our painted walls are the natural tool. A mural can show a puzzle's idea before the puzzle. Murals and marks should be painted by Gond artists if we present them as Gond-inspired.

### 6.8 Touch controls
- **Fact:** Apple advises a thumbstick that appears where the thumb lands, at least 44×44 pt for frequent buttons and 28×28 pt for others ([guidelines](https://developer.apple.com/design/human-interface-guidelines/game-controls.md)). Accessibility guidance asks for large, well spaced controls ([Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/?p=3181)).
- **Opinion:** *Mikey Shorts* removed the up and down axis to flow better ([case study](https://gamedeveloper.com/design/mikey-shorts-a-case-study-of-optimizing-controls-for-mobile-platformers)). *Descenders* found shoulder-style buttons hard on touch ([developer](https://www.gamedeveloper.com/game-platforms/deep-dive-creating-the-touch-controls-for-descenders-on-mobile)).
- **Ours:** left thumb leans; buttons appear only when usable. It has not been played properly on a phone.
- **Mine:** we can't drop up and down (swimming and climbing). Avoid any puzzle needing three buttons at once or fine aiming.

### 6.9 Playtesting with real people
- **Opinion (Valve, [slides](https://cdn.fastly.steamstatic.com/apps/valve/2009/GDC2009_ValvesApproachToPlaytesting.pdf)):** a design is a guess and a playtest tests it. Watch directly, because people don't say everything. "People don't know why they do what they do." Watching can change how they play.
- **Mine, a simple plan:**
  1. Five people who have never seen it. Include one who rarely plays games, and two on a phone.
  2. Say: "Play as you like. I won't help." Then stay quiet.
  3. Record the screen. Note time per chapter, every death place, every stop over 30 seconds, every "what do I do?"
  4. After: "What happened in the story? What was best? When did you want to stop?"
  5. Fix, then test with new people.

### 6.10 Gond culture and Gond artists
**Facts**
- Gond painting of Madhya Pradesh received a GI tag in 2023 ([Mongabay](https://india.mongabay.com/2024/03/converting-folklores-to-fine-art/), [ThePrint](https://theprint.in/india/madhya-pradeshs-gond-painting-gets-gi-tag/1511637/)). Patangarh is a centre with many artists; Jangarh Singh Shyam is central to the modern form (Mongabay).
- Pardhan Gond bards carry stories with the *bana*; artists have their own infill patterns and take commissions ([PARI](https://ruralindiaonline.org/articles/the-visual-storyteller-of-patangarh)). Signature patterns are [reported to be registered](https://www.memeraki.com/blogs/posts/signature-patterns-in-gond) (search summary).
- The Mahua tree matters deeply, and deities such as Bagh Dev appear in the art (Mongabay). **Our Baghdev scene needs Gond advice for this reason.**
- *Never Alone* was built with an Alaska Native community: elders, a storyteller as writer, family permission for the story, short videos of the people ([postmortem](https://gamedeveloper.com/audio/postmortem-e-line-media-and-upper-one-games-i-never-alone-i-), [NPR](https://www.npr.org/sections/codeswitch/2014/11/21/365791351/updating-centuries-old-folklore-with-puzzles-and-power-ups)).
- I found **no** Indian game that uses Gond art with Gond artists taking part. That does not prove none exists.

**Opinion:** a [2025 paper](https://ijcrt.org/papers/IJCRT2605187.pdf) recommends artists' approval, participation and fair pay (I read fragments only).

**Mine**
- Hire at least one Gond painter **before** making new art, not at the end. Pay, credit by name, agree in writing where their work may appear.
- Ask them what must not be shown. Let them refuse.
- Say "inspired by Gond visual traditions" until advised otherwise. Our story is our own, not a Gond tale.
- Our current rule (only shared marks, no signature patterns) is sensible but was made from web reading. An artist should check it.

---

## 7. Forty ideas for our game

**Size** (mine): **S** days, **M** one to three weeks, **L** more than three weeks, for level, code and art together. These are rough guesses.
Sources give the **principle**. The ideas are mine; none copies a puzzle or level from another game.

### Deepen what we have

| # | Idea and how it works | Uses | Principle from | Size | Risk |
|---|---|---|---|---|---|
| 1 | **Four steps for every mechanic.** Plan safe, costly, turned round, mixed before building | all | [Hayashida](https://www.gamedeveloper.com/design/the-secret-to-i-mario-i-level-design) | S (planning) | Turns formulaic if every one is paced alike |
| 2 | **Pattern stones return.** Later stones grow things sideways, upward, or for a few seconds only, so order matters | pattern bridge | Hayashida | M | Growth timing feels unfair |
| 3 | **Lamps that carry.** A seed lamp can be pushed or floated to where its light is needed | seed lamps, push, water | [Cocoon](https://gamedeveloper.com/design/the-challenges-of-laying-worlds-upon-worlds-in-puzzle-game-cocoon) reuse | M | Lost objects need instant reset |
| 4 | **The water clock.** A whole Chapter 2 area where one water level changes every part of it | water level stone, lotus | [Aonuma](https://gameinformer.com/b/news/archive/2009/11/29/aonuma-apologizes-for-water-temple), as a warning | L | Backtracking and confusion |
| 5 | **Floating things as keys.** Lotus, logs and pads go where current and level take them | lotus, log, currents | [Carlsen](https://www.gamedeveloper.com/game-platforms/gdc-europe-i-limbo-i-s-carlsen-on-making-players-your-worst-enemy-and-your-best-friend) | M | Fiddly physics |
| 6 | **Current you turn.** Move a stone to steer a stream, which then drives something | currents, push | Carlsen: wrong answers visible | M | Hard to read in still art |
| 7 | **Turtles with habits.** They dive on weight, so a stone or a second trip changes the path | turtles, push | Hayashida | S | Waiting feels slow |
| 8 | **Bamboo as a tool.** Bend it to throw a stone, ring something far, or bridge a gap, not only herself | bend bamboo | Hayashida | M | Aiming on touch |
| 9 | **Wind she changes.** Lower or raise a screen of leaves to aim gusts for gliding | gusts, glide | mine; [Totten](https://gamedeveloper.com/design/excerpts-from-an-architectural-approach-to-level-design) on teaching spaces | M | Invisible wind; show it with leaves |
| 10 | **Fireflies as something you place.** Leave them in one spot and walk on with less light | fireflies, send light | [Shady Part of Me](https://www.gamedeveloper.com/disciplines/playing-with-light-and-dark-in-the-ambitious-debut-i-shady-part-of-me-i-) | M | Darkness hides the goal |
| 11 | **Longer mirror chains.** Moonflowers split, block or pass light while she moves through it | moonflowers, beams | [Morkredd](https://80.lv/articles/morkredd-building-gameplay-with-shadows) crisp edges | M | Turn-everything guessing |
| 12 | **Her own shadow.** Stand in a beam to shade a flower that must stay shut | beams, light rules | [Schim](https://www.gamedeveloper.com/art/considering-light-and-shadow-in-spirited-platformer-schim) | M | Precision frustration |
| 13 | **Plant now, climb later.** Several seedlings; where you tend them in the past decides your route | Remember, sapling | [Braid](https://en.wikipedia.org/wiki/Braid_(video_game)): one rule, many uses | M | Player forgets what changed |
| 14 | **One thing time can't touch.** A clear glow marks objects that stay put in both times; carry them across | Remember, push | Braid | M | Needs very clear marking |
| 15 | **Water from the past.** Fill now's dry place with then's water, and swim where you once fell | Remember, swim | [Dishonored 2](https://gamesradar.com/games/stealth/dishonored-2s-best-level-took-inspiration-from-bioshock-2s-time-traveling-story-moment-we-wanted-to-push-that-idea-a-bit-more): read one time from the other | M | Getting stuck inside things; reset |
| 16 | **The Watcher returns twice**, with one new rule each time: it follows light; it can be led to break a wall | Watcher, send light | [Little Nightmares](https://en.wikipedia.org/wiki/Little_Nightmares) hide and seek | M | Stealth with instant failure annoys |
| 17 | **Weight everywhere.** Pans, sinking logs and hanging roots answer to weight: stones, water jars, herself | pans, turtles, vines | Hayashida | M | Too physics-like |
| 18 | **Breath that carries things.** The tree's breath lifts seeds and lamps, not only the scarf | breath, updrafts | mine | S | Waiting on a cycle |
| 19 | **Bloom and Rush earn their place.** Areas where Bloom wakes plants and Rush crosses light before it goes | Bloom, River's Way | [GRIS](https://en.wikipedia.org/wiki/Gris) powers as keys | M | Feels like a button lock |
| 20 | **Mixed finales.** Each chapter ends with a space using its idea plus one older one | all | [Cocoon](https://gamedeveloper.com/design/the-challenges-of-laying-worlds-upon-worlds-in-puzzle-game-cocoon) late twist | L | Difficulty jump |

### Places, exploring and reasons to return

| # | Idea and how it works | Uses | Principle from | Size | Risk |
|---|---|---|---|---|---|
| 21 | **The Mahua hub.** After Chapter 1, return to the great tree between chapters. Branches bloom and open the next path | Chapter select, tree art | [GRIS](https://en.wikipedia.org/wiki/Gris), [Team Cherry](https://www.pcgamer.com/how-to-design-a-great-metroidvania-map/) | L | Walking with nothing to do; needs story decision |
| 22 | **The village that fills up.** Each chapter brings something back; people or animals return | village art, cutscenes | [Worch and Smith](http://www.worch.com/files/gdc/What_Happened_Here_Web_Notes_Small.pdf) | L | Story is on hold; much art |
| 23 | **Later skills open earlier places.** Marked nooks in Chapters 1 to 3 that need glide twice, light or Remember | all | [Ori](https://en.wikipedia.org/wiki/Ori_and_the_Blind_Forest) | M | Skills do not carry back today; must change |
| 24 | **Shortcuts that stay.** Knock down a vine or grow a root once; it remains | vines, pattern stone | [Blasphemous](https://gamedeveloper.com/design/how-i-blasphemous-i-level-design-iterates-on-classic-metroidvanias) | S | Saving more state |
| 25 | **One tall level per act**, with the goal seen from the bottom and the start seen from the top | climb, double jump | [Totten](https://gamedeveloper.com/design/excerpts-from-an-architectural-approach-to-level-design) | L | Long falls; checkpoints needed |
| 26 | **Lookout nooks.** Sit on a bough; the view pulls back and shows where you have not been | camera | Totten [prospect and refuge](https://gamedeveloper.com/design/designing-better-levels-through-human-survival-instincts) | S | Art edges show when zoomed out (seen on phone) |
| 27 | **Feathers open something.** Every three feathers open one hard side room | feathers | [collectibles critique](https://gamedeveloper.com/design/collectibles-subtraction-by-addition) | M | Gating story behind counting |
| 28 | **A painted wall that fills.** Each secret found paints one part of a mural in the village | feathers, songs, wall | [Smith](https://niemanstoryboard.org/2011/01/14/harvey-smith-on-environmental-storytelling-and-embedding-narrative/) | M | Needs a painter |
| 29 | **Songs in every chapter**, each with its own route idea, leading to a secret | song trails | [Celeste](https://en.wikipedia.org/wiki/Celeste_(video_game)) optional challenge | M | The lead disliked note sounds; keep it quiet |
| 30 | **One hidden thread** across all six chapters that changes one thing in the ending | any | [INSIDE](https://en.wikipedia.org/wiki/Inside_(video_game)) | M | Players miss it entirely |

### Story, friends and comfort

| # | Idea and how it works | Uses | Principle from | Size | Risk |
|---|---|---|---|---|---|
| 31 | **Murals that teach.** A wall painting shows a mechanic's idea before you meet it | Gond-coloured walls | Worch and Smith | M | Players don't read them; must not invent Gond meaning |
| 32 | **Two-time storytelling.** A room tells what happened by comparing then and now, with no words | Remember | Smith: pull, not push | M | Art done twice |
| 33 | **A small bird friend.** Never harmed. One job: rest on a thing to add its tiny weight, or show where to look when asked | weights, light | [Lana](https://en.wikipedia.org/wiki/Planet_of_Lana), [good companion](https://gamedeveloper.com/design/a-good-companion---balancing-emotions-and-practicality-when-designing-companion-characters) | L | Babysitting; needs lead's approval |
| 34 | **The deer comes back** as a short second ride where you steer a choice of paths | deer ride | [Agro](https://gamedeveloper.com/design/a-good-companion---balancing-emotions-and-practicality-when-designing-companion-characters) | M | Expensive for a few minutes |
| 35 | **Gentle hint.** After a long time without progress, the petal or a bird drifts toward the next thing. Can be turned off | petal, animals | Carlsen on hints | S | Spoils thinking if too early |
| 36 | **Assist options:** slower chases, longer air, longer light, skip a boss | settings | [Thorson](https://www.vice.com/en/article/celeste-difficulty-assist-mode) | S | Testing more settings |
| 37 | **Calm rooms** after hard parts: water, animals, a view, nothing to solve | gentle animals | [Shady Part of Me](https://www.gamedeveloper.com/disciplines/playing-with-light-and-dark-in-the-ambitious-debut-i-shady-part-of-me-i-) | S | Turns into walking filler |
| 38 | **Leave and return.** A puzzle's optional branch can be skipped and solved later | hub, secrets | [Braid](https://en.wikipedia.org/wiki/Braid_(video_game)) | S | Player forgets it exists |

### Making it

| # | Idea and how it works | Uses | Principle from | Size | Risk |
|---|---|---|---|---|---|
| 39 | **Beat chart and grey-box first.** One page per chapter, then plain-block levels tested before painting | existing test tools | [Totten](https://gamedeveloper.com/design/excerpts-from-an-architectural-approach-to-level-design), [Faxe and Enfors](https://news.xbox.com/en-us/2026/03/03/planet-of-lana-ii-puzzle-design/) | S | Our ground is painted by script; a plain mode may be needed |
| 40 | **A play log.** The game notes time, falls and stops per place during tests, saved on the device only | saving | [Valve](https://cdn.fastly.steamstatic.com/apps/valve/2009/GDC2009_ValvesApproachToPlaytesting.pdf) | S | Tell testers; keep no personal data |

---

## 8. My top 10, ranked

| Rank | Idea | Why |
|---|---|---|
| 1 | **Watch five people and log it** (40, plan in 6.9) | Every time figure is a guess. It is cheap and can change the whole list |
| 2 | **Beat chart and grey boxes** (39) | Stops us painting levels that don't work. Painted ground is our most expensive thing to redo |
| 3 | **Four steps for every mechanic** (1) | The main way to longer without filler, using what we already built |
| 4 | **Grow Remember** (13, 14, 15, 32) | Our most distinct idea; serves puzzles and story at once; currently one short chapter and part of another |
| 5 | **Grow light** (10, 11) | Chapter 4's "one idea" is strong and barely used; also improves the send-light ability |
| 6 | **Grow water** (4, 5, 6) | Chapter 2 is the showpiece and its puzzle appears once. Start small (5 and 6) before the big area (4) |
| 7 | **Mixed finales** (20) | Where "clever" comes from, and answers "too easy" |
| 8 | **Skills open earlier places, with shortcuts** (23, 24) | Exploration and time from art we already have |
| 9 | **The Mahua hub** (21) | Gives the game a heart and makes progress visible. Ranked low only because it waits for the story |
| 10 | **Rewarding secrets** (28, 27) | Gives a reason to look around; the painted wall can tell story without cutscenes |

**Not in the top 10 on purpose:** the companion bird (large, risky, needs your approval), more bosses and combat (your feedback and the design document point the other way), a second deer ride (costly per minute).

**A possible order of work (mine):** test now → rebuild one chapter to 25 minutes as a proof, probably Chapter 2 or 5 → test again and time it → only then plan the other five and the hub. If one chapter can't reach 25 good minutes, the 3 to 4 hour goal should be revisited early.

---

## 9. What to avoid

- **Length by repetition:** the same jump gap or lamp puzzle again with nothing new.
- **Collectibles that only count.**
- **Long walks** back through a place that has not changed.
- **New mechanics in every level** that never return (our current habit).
- **Puzzles where the answer is clear and doing it is hard.**
- **Guess-and-die traps**, especially in the second half.
- **Difficulty spikes in chases**, and checkpoints far from the hard part.
- **Saving that costs something**, or places that close for good.
- **A companion** that dies, blocks, lags or takes control.
- **Clutter:** growth and sound effects everywhere (the lead already disliked both).
- **Puzzles needing fine aim or three fingers** on a phone.
- **A large open map.** It multiplies art and getting lost.
- **Copying** another game's rooms.
- **Using signature patterns, deities or rites** without Gond advice; inventing meanings; calling it "Gond art" to sell without permission and credit.

---

## 10. Questions only you can answer

1. Is 3 to 4 hours for a **first play including optional things**, or for the main path alone?
2. How much time and money do we have? Who else draws, writes or tests?
3. Phone first, or computer first?
4. One straight journey with small side paths, or a hub you return to?
5. What is the story now? Is it the missing brother? Why is the Mahua fading?
6. Should it get harder than today? Who is the player: a child, a newcomer, a platform fan?
7. Do you want the staff combat and bosses to grow, stay, or shrink?
8. Do you want a companion? Which animal, if any?
9. Can we hire a Gond painter? Do you know one, and what is the budget?
10. How far may Baghdev's rules go? I have proposed nothing new for him.
11. May cast such as the Bamboo Maiden, River Spirit or Storykeeper appear?
12. Will you sell the game? That changes the voice licence and the Gond questions.
13. Which part of today's game do **you** love most? We should grow that first.
14. Should `main` be brought up to date with the branch that holds the game?

---

# Part 2: presentation, polish, production and culture

Added 28 December 2026. Same rules: **Fact**, **Opinion**, **Mine**. In the tables, "Based on" names the source of the principle; the proposal itself is mine. Sizes: **S** days, **M** one to three weeks, **L** longer (rough guesses).

**Your rules that these proposals keep:** no tune under her steps; no music while walking; Baghdev's scene stays silent; the storyteller's voice is not altered; no clutter of sprouting plants. Where a proposal would touch one of these, it says **needs your yes**.

## P0. What the game already does

I read the newest code (`04cf269`). Much of the usual advice is **already in**.

| Area | Already there (fact) | Missing (fact, as far as I found) |
|---|---|---|
| Camera | looks ahead by speed (130 px); follows height only on landing, climbing or leaving a comfort band; zoom set per place; focus points that already show some results and reveals; small shake; a soft dip on landing | no setting to turn shake off |
| Movement | 0.10 s coyote time, 0.12 s jump buffer, short and tall jumps, lighter gravity at the top, faster fall, 0.05 s knee bend | no corner correction found |
| Sound | layered ambience beds that change with life, night and danger; random far sounds; planned hushes; muffled under water; world ducks 21 dB for the storyteller; limiter | **one footstep set for all ground**; no positional or stereo placement; one volume switch (on, quiet, off) |
| Music | only with beings of light, on the two rides, in memories, at the end | no layers that follow play |
| Animation | built in code: breathing, blinking, head follows things, tired breathing, looks around, pre-jump bend, dust, leaning grass | not judged by eye in motion by me |
| Picture | five parallax depths, mist, light shafts, water, sway, rain, stars, fireflies, petals, patterns in the ground | speed on a real phone or Mac unmeasured |
| Comfort | Gentle journey, words of help, lightning off, light picture mode, a knocking petal when stuck, play times | no key remapping, no text size, no shake or slow-motion switch |

## P6. Cinematic presentation, sound and immersion

### Camera direction

**What others do**
- Itay Keren's study of side-scroller cameras describes look-ahead, snapping to platforms, per-region settings, zoom, and "attractors" that pull the view toward something important ([article](https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers)).
- Little Nightmares chose a tight "dollhouse" view so players can't fully judge space or danger, and accepted some control trouble for that feeling ([Tarsier](https://gamedeveloper.com/design/crafting-the-bizarre-off-kilter-gameworld-of-i-little-nightmares-i-)).
- Ori's team made the character **very small** on screen on purpose, to see further and feel the forest is huge ([Xbox Wire](https://news.xbox.com/en-us/?p=4339)).
- Planet of Lana's director values that a side view gives full control of framing, with a dark foreground like a stage ([interview](https://gamedeveloper.com/business/exploring-the-art-and-animation-behind-hand-painted-odyssey-i-planet-of-lana-i-)).
- Xbox guidance: let players turn off camera shake and bobbing ([XAG 117](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)).

**A tension to know:** our lead found her too small on a phone, and the game now comes 15% closer there. Ori's "tiny hero" framing needs a big screen. Use wide shots as moments, not as the default.

### Sound

**What others do**

| Game | Approach | Source |
|---|---|---|
| Limbo | The director wanted the boy's own sounds up front, silence and subtlety in the ambience, and **no music that steers feelings**. The composer distorted sounds that had too clear an identity | [Designing Sound](https://designingsound.org/2011/08/01/limbo-exclusive-interview-with-martin-stig-andersen/), [Game Developer](https://gamedeveloper.com/audio/-i-limbo-i-sound-design-ambiguity-is-the-key-to-atmosphere) |
| INSIDE | The boy's breathing drives his chest movement; special sound transitions cover death and return, so one cue isn't heard again and again | [MCV](https://mcvuk.com/?p=68239); [talk summary](https://gamedeveloper.com/audio/video-designing-the-audio-for-i-inside-i-a-game-that-listens). Also recorded sound through a human skull ([PC Gamer](https://pcgamer.com/inside-used-a-real-life-human-skull-to-create-its-music-and-sound)) |
| Ori | Music carries the broad feeling, effects carry the detail. Each area has its own instruments. A 12-minute suite follows progress through one great tree | [MCV interview with Gareth Coker](https://mcvuk.com/?p=69409) |
| Planet of Lana | Music mostly in cutscenes, so ambience leads. **Stand still and the world grows richer**. Footsteps were performed on real surfaces | [A Sound Effect, Francesco Ameglio](https://www.asoundeffect.com/planet-of-lana-game-audio/); its composer asked for one scene with no music ([interview](https://lacedrecords.co/blogs/news/takeshi-furukawa-bet-big-on-bold-melodies-for-planet-of-lana), search summary) |

**Agreement:** all four let the world be heard. **Difference:** Ori leans on music; Limbo refuses it. We are on Limbo's side, by your choice.

### Animation and movement

**Facts and opinions**
- Anticipation gives weight, but too much makes control feel late; enemy wind-ups should be longer than the player's ([Jonathan Cooper](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)).
- Cloth and hair follow-through can be done by the engine; give control back early so follow-through never delays input (same family of advice).
- Celeste widens timing and position windows in the player's favour ([Thorson](https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html)).
- INSIDE's late creature mixed physics and hand animation ([GDC talk listing](https://gdcvault.com/play/1024126/Huddle-up-Making-the-SPOILER), not watched).
- Planet of Lana dropped flat frame-by-frame animation for 3D characters after early feedback ([interview](https://gamedeveloper.com/business/exploring-the-art-and-animation-behind-hand-painted-odyssey-i-planet-of-lana-i-)). Our puppet built in code is a third way; keep it.

**Animals (mine):** an animal should notice before it acts (ears, head, stop), act for its own reason, and never loop in step with another.

### Set pieces

**What others do**
- Little Nightmares first planned bigger platforming, then cut it through testing and mixed hiding, puzzles and chases so no one mode lasts long ([Tarsier](https://gamedeveloper.com/design/crafting-the-bizarre-off-kilter-gameworld-of-i-little-nightmares-i-)).
- Ori's rising-water escape in the Ginso tree was too hard for some players; the studio said so afterwards (search summary). Critics also blamed Ori's escapes for spikes (Part 1).
- Planet of Lana's sound team built light-beam and tone puzzles as musical set pieces ([source](https://www.asoundeffect.com/planet-of-lana-game-audio/)).

**For a small team (mine):** a set piece is cheap when it reuses a learned move, one big painted thing, the camera and sound. It is expensive when it needs new animation, a new creature or new controls.

## P7. Environment art and atmosphere

**Facts**
- INSIDE's lighting is **hand-placed layers of light and shadow pictures**, with no automatic global lighting. The team could be precise because they knew where the camera would be ([Playdead](https://blog.playdead.com/articles/the_lighting_of_inside/lighting_of_inside.html)).
- Ori used over 7,000 hand-painted graphics ([Xbox Wire](https://news.xbox.com/en-us/?p=4339)). That is not our scale.
- Hollow Knight layers background, play plane and foreground ([analysis](https://medium.com/3d-environmental-art/the-art-of-hollow-knight-f4c05dda3882), search summary).
- Godot offers 2D lights and shadow casters ([docs](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html)).

**Mine: greatest gain for least work**
1. **One light direction and colour script per chapter**, written down.
2. **Value first:** path sharpest and lightest edge, background hazier, front darkest. Our own Visual Evolution rules already say this; apply them to all nine levels.
3. **One landmark per level**, seen early.
4. **Things that answer her:** grass, water rings, birds lifting. Small, not sprouting.
5. **Weather as a change of the same art** (rain, mist, evening), not new art.
6. **A speed budget:** measure on a real phone before adding layers. Our known issues already say the big see-through pictures are the first suspects. I found no source on this for Godot, so measure rather than guess.

**Seasons (mine):** the Mahua flowers in spring in our own story. A season per act would be beautiful and expensive. Use light and petals instead, and ask a Gond advisor what each season means before showing seasonal work.

## P8. Player experience and polish

| Topic | Fact or opinion | For us (mine) |
|---|---|---|
| Forgiveness | Celeste: early and late jumps, half gravity at the top, corner help, kept momentum ([Thorson](https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html)) | We have most. Add head-corner and ledge-lip nudges |
| Acceleration | Camera smoothing and movement shape comfort (Keren) | Don't retune numbers before testers say so |
| Controller, keyboard | XAG and game accessibility guidance favour settings the player controls | Add rebinding; show the right button names for the device |
| Touch | Part 1, 6.8 | Test on a real phone first. Let players resize and move buttons |
| Motion | Turn off shake and bobbing ([XAG 117](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117)); test for flashing ([XAG 118](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/118)) | Switches for shake and slow-motion; check the thunder and the Fade |
| Death and return | INSIDE shapes sound through death and return | We fade in 0.28 s and reset: good. Keep ambience running through it; vary the sound |
| Checkpoints | Part 1, 6.6 | A light before every puzzle and inside every chase |
| Feedback | Sound and picture should both tell ([XAG 103](https://learn.microsoft.com/en-gb/gaming/accessibility/xbox-accessibility-guidelines/103), title and search listing only) | Every sound cue gets a visible twin, for players who can't hear |
| Frustration | Celeste: assists and optional hard content | Keep challenge; shorten the walk back, not the puzzle |

## P9. Production and commercial success

**Facts**
- US list prices on Steam, read 28 December 2026 (all were on sale that day at 75 to 90% off): [Limbo](https://store.steampowered.com/app/48000/) $12.49, [GRIS](https://store.steampowered.com/app/683320/) $14.99, [Planet of Lana](https://store.steampowered.com/app/1608230/), [Little Nightmares](https://store.steampowered.com/app/424840/), [Ori Definitive](https://store.steampowered.com/app/387290/) and [Celeste](https://store.steampowered.com/app/504230/) $19.99, [INSIDE](https://store.steampowered.com/app/304430/) $24.99.
- Steam refunds any game on request within two weeks if played **under two hours** ([Steam](https://store.steampowered.com/steam_refunds/)). A game shorter than that can be finished and returned.
- Steam asks developers to disclose AI-made content that players see or hear ([PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)). **Our voice and songs are AI-made**, and 17 voice lines are from a plan that does not allow sale. Check Valve's current form before release.

**Opinions and partial evidence**
- One [analysis of 47 indie horror games](https://www.steampageanalyzer.com/blog/indie-horror-game-mistakes-steam-reviews): "too short" was common but mostly inside positive reviews; "not worth its price" mostly came with a thumbs down. Small sample, another genre.
- Little Nightmares III drew "too short for the price" complaints ([report](https://intoindiegames.com/features/news/little-nightmares-3-launched-to-nearly-23k-players-on-steam-with-mixed-reviews/)).
- Chris Zukowski: puzzle platformers are among the hardest genres to sell on Steam, and linear story games face headwinds unless their look is exceptional ([article](https://howtomarketagame.com/?p=1551)). A demo helps wishlists ([GamesRadar](https://www.gamesradar.com/games/valve-knows-it-i-know-it-and-you-need-to-know-it-steam-expert-tells-indie-devs-to-give-away-demos-because-actually-playing-a-game-beats-all-other-marketing), search summary).
- Trailer editor Derek Lieu: open on gameplay, show the genre fast, no long logos ([PC Gamer](https://www.pcgamer.com/the-art-of-making-effective-game-trailers), partly search summary).
- **Disagreement:** some developers say a short, strong game is worth its price; Zukowski and others say Steam buyers favour length.

**Mine**
- **Why buy it:** a hand-painted central-Indian forest, a grandmother's story never explained aloud, and remembering as a puzzle. That is the pitch. "A nice platformer" is not.
- **Why recommend it:** one moment people describe to a friend (the petal; the well filling), and no frustration that sours the end.
- **Price:** at 3 to 4 strong hours, about $12 to $17; under 2 hours, under $8. Regional prices for India: not researched.
- **Screenshots:** the deer's ride, the sky road, the great well, the night garden, a painted wall. Each should read at thumbnail size.
- **Trailer (about 60 seconds):** run and glide at once; one puzzle solved by remembering; the chase; silence; the Mahua.

**Production priorities (mine):** test with people → fix clarity → footsteps and positional sound → grow the other chapters → cultural collaboration → trailer and demo.

## P10. Gond culture: doing it right

**Gond people are not one culture.** Communities differ by region and language. Muria and Maria of Bastar (recorded by [Roderic Knight](https://folkways-media.si.edu/docs/folkways/artwork/FW04028.pdf)), Pardhan Gond bards and painters around Mandla and Dindori, Raj Gonds further south: don't blend them into one "tribal look". **Ask which community's life our village is near.** Our village research is from writing about Kanha, Umaria, Mandla and Bastar, which already mixes places.

| Area | What sources say | What to do (mine) |
|---|---|---|
| Music | Pardhan bards play the *bana*, a three-string fiddle, for epic songs, and are also seen as messengers of a deity; a few play a rare harp ([Knight](https://www2.oberlin.edu/faculty/rknight/pardhan.htm)). Karma dance uses *mandar* and *timki* drums and *manjira* cymbals ([UNESCO-ICHCAP recording](https://archive.unesco-ichcap.org/eng/ek/sub2017_2/pdf_file/handbook_cd7.pdf), search summary). Muria and Maria: horns, jaw harp, flutes, log drum, many drums ([Folkways notes](https://folkways-media.si.edu/docs/folkways/artwork/FW04028.pdf)) | **Do not synthesise the bana or imitate epic singing.** Its sound is tied to sacred stories. Ask players of these instruments |
| Visual art | Mud-wall *digna* patterns and *bhittichitra* paintings; modern painters have personal signature patterns ([IJIH article](https://ijih.org/volumes/article/1045)) | Commission; credit by name |
| Nature | Mahua is food, income and sacred; animals, trees and humans are painted as related (same, and Part 1) | Show use and care, not only worship |
| Buildings | Courtyard houses, mud walls, tiled roofs, a raised sitting platform (student and informal sources only; search summaries) | Have an advisor check the village art |
| Stories | Told orally, often in Gondi; a narrator may change language when the story turns ([IJIH](https://ijih.org/volumes/article/1045)) | Our story is ours. Never label it a Gond tale |
| Symbols | Meanings belong to communities | No invented meanings. No deity, rite or sacred mark without permission |

**How to work with people**
- Principles from wider practice: consent, consultation, credit and shared benefit ([WIPO on Australian protocols](https://www.wipo.int/en/web/wipo-magazine/articles/working-ethically-with-indigenous-cultural-and-intellectual-property-australia-launches-new-protocols-55714), search summary). Those are written for another country; take the ideas, not the legal text. [Local Contexts labels](https://localcontexts.org/labels/traditional-knowledge-labels/) show how communities mark conditions of use.
- Starting points to write to: the [Tribal Museum, Bhopal](https://mptribalmuseum.com/english); the [Adivasi Lok Kala Academy](https://www.wikipedia.org/wiki/Adivasi_Lok_Kala_Academy); painters' collectives around Patangarh and Bhopal (PARI, IJIH). I have contacted no one.
- **Roles to fill, each paid:** a painter, a musician, a storyteller or Gondi speaker, and a cultural advisor. Your own family and people come first if they wish.
- Agree in writing: what is used, where, for how long, the fee, the credit, the right to say no, and what happens if the game is sold on.

---

## D1. Cinematic direction (proposal)

**In one line:** *a small person, a great forest, and nothing explained.*

**Five pillars**
1. Play is the cinema. Take control away only for the story scenes.
2. One thing to look at in each frame.
3. Quiet before and after anything big.
4. The forest reacts first, the music last.
5. Never explain the petal.

**Camera rules**

| Moment | Camera | Control |
|---|---|---|
| Walking | close, gentle look-ahead (as now) | full |
| Puzzle | hold still, wide enough to show cause **and** effect together | full |
| Exploration | ease out near a lookout; lean toward a secret | full |
| Discovery | slow pull back, 2 to 4 s, when she reaches the viewpoint | keeps moving |
| Chase | look further ahead, steadier height, no zoom jumps; the threat always at the edge of frame | full |
| Emotional moment | drift close, very slow; let ambience fall away | walk only |
| Result far away | a short glance to it, then back; skippable, only the first time | paused briefly |
| Story scene | authored (as now), skippable | none |

**When to script:** only when the player could not otherwise see what matters (a far result, a first reveal). Otherwise use a region setting or an attractor.

**Comfort:** shake small and switchable; no zoom during precise jumps; keep the phone zoom rule.

**Each level's page before building (mine):** feeling in three words; one landmark; one reveal; one quiet; one danger; where the camera changes and why.

## D2. Audio and music direction (proposal)

**Principle:** the forest speaks; music is a visitor.

**Layers, from bottom to top**
1. **Air:** wind through leaves, mist.
2. **Life:** birds by day, insects and frogs by night; thins as the grey comes.
3. **Water and weather:** river, falls, rain, thunder.
4. **Her:** steps by surface, cloth, breath, scarf.
5. **Things:** wheels, stones, lamps, plants.
6. **Signals:** what she can use, danger coming.
7. **Voice.** 8. **Music**, rarely.

**Terrain:** leaf litter, soft earth, stone, wood, shallow water, mud wall or ledge, light bough. Four to six variants each.

**Positional sound:** things on screen should come from their side and grow with nearness. Godot has 2D positional players and audio buses with effects ([buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html)). **Spaces:** a short echo in the vault, the well and the trunk.

**Cues that help**
- One sound for "you can touch this", one for "you changed something", one for "something far changed" (placed on that side).
- The grey is heard before it is seen.
- Always with a visible twin.

**Silence:** Baghdev; before the Mahua blooms; after a death in the story; the first second inside a memory; the moment her light is let go. Silence means thinning to breath and one far sound, not a hard cut.

**Music identity** (all **needs your yes**, and a musician's advice)
- Now: AI songs with hand drums, clay and log drums, iron scraper, ankle bells, jaw harp, horn, humming.
- Better: record a paid Gond musician or singer for the themes, with consent for game use.
- Ambient ideas that borrow no tradition: low drones from natural sources (wind in bamboo, bowed wood), slow pulses, wordless humming by a hired singer.
- **Adaptive, within your rules:** not walking music. Only let existing songs breathe: a thin layer when a being of light is near, a fuller one on the rides, gone on failure. Godot has [interactive](https://docs.godotengine.org/en/stable/classes/class_audiostreaminteractive.html) and [synchronised](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html) music streams for this.

**Settings:** separate sliders for music, forest, effects and voice.

**Before release:** 17 voice lines re-recorded, licences confirmed, AI use disclosed, and someone must **listen** to the whole game. Much of its sound has only been measured.

## D3. Animation and movement checklist

Tick each in motion, at real speed, on a phone and a computer.

**Response**
- [ ] A press shows on screen at once
- [ ] Jump from a ledge just left still works; early press still works
- [ ] Turning feels quick; stopping doesn't slide
- [ ] No animation delays the next input

**Weight**
- [ ] Knees bend before a jump; a fall from height lands heavier than a hop
- [ ] Hair, scarf and hem keep moving after she stops
- [ ] Arms and lean follow speed and slope
- [ ] Feet don't slide on the ground

**Actions**
- [ ] Climbing: hands close round the vine (known issue today)
- [ ] Ledge top: a proper pull-up (known issue today)
- [ ] Swimming under water has its own stroke (known issue today)
- [ ] Pushing shows effort; touching shows care
- [ ] A crouch or crawl only where a level needs it (she has none today: don't add one for its own sake)

**Feeling without words**
- [ ] Afraid, cold, tired, curious and at peace read apart, even small (two look close today)
- [ ] Head looks at what matters before she gets there
- [ ] Idles differ by place, and are not repeated soon
- [ ] One gesture belongs to the story: the knock

**Animals**
- [ ] Notice, pause, then act
- [ ] No two move in step
- [ ] The deer has enough drawings at full gallop (nine today)

**World**
- [ ] Grass, water, birds react to her
- [ ] Objects have weight: they start slow and settle

## D4. Art and atmosphere roadmap

| Stage | Do | Done when |
|---|---|---|
| 1 Measure | frame rate on a real phone and a Mac; screenshots of all nine levels side by side | numbers written down |
| 2 Read | path contrast, hazards and touchables readable at phone size | a new player finds the path in every still |
| 3 Script | light, colour and weather per level on one page each | levels no longer share the same ledge look |
| 4 Landmarks | one per level, seen early | testers can name it |
| 5 Reaction | water rings, grass, birds in every level | each place answers her |
| 6 Moments | art for the chosen set pieces | they work muted, and with eyes closed |
| 7 With a painter | walls, village, patterns reviewed or repainted | credited and approved |

**Known art faults to fix first** (from our known issues): black rock below ground, straight-topped moss, a cut root end, repeated bough drawings, her blending into the Mahua's trunk in one version.

## D5. Cinematic moments (18)

| # | Moment | What the player does | Uses | Based on | Size |
|---|---|---|---|---|---|
| 1 | **First sight of the Mahua** from a high bough; view opens, birds lift | walks to the edge | camera, birds | Journey's distant goal | S |
| 2 | **The grey takes a grove** behind her, sound dying tree by tree | runs | chase | Limbo's silence | S |
| 3 | **The great fish** passes beneath, far bigger than the screen | swims with it | Ch2 fish | Ori's small hero | M |
| 4 | **The river returns**: dry bed fills as she runs ahead of the front | leaps to higher stones | water | small-team reuse | M |
| 5 | **Behind the falls:** glide through the curtain into a quiet cave | steers | glide | Little Nightmares pacing | M |
| 6 | **Bamboo bows as one** in the storm, forming and breaking paths | times jumps | bend, gusts | Ori set pieces | M |
| 7 | **Lightning shows the moth** in shapes behind the bamboo before the fight | climbs | storm | INSIDE hand-placed light | S |
| 8 | **The deer chooses:** at a split she leans for the path | leans | ride | interactive set piece | M |
| 9 | **Fireflies leave her** one by one and gather into a far shape | follows | light | Lana's stillness | S |
| 10 | **Stand still in the night garden** and it fills with sound and small lights | waits | ambience | [Planet of Lana](https://www.asoundeffect.com/planet-of-lana-game-audio/) | S |
| 11 | **The sky road**, her steps the only near sound | runs | Ch4 | silence | S |
| 12 | **A memory spreads** across a whole village from her hand | walks through it | Remember | Braid's one clear rule | M |
| 13 | **The wall falls in one time and stands in the other**; she switches mid-leap | switches | Remember | [Effect and Cause](https://en.wikipedia.org/wiki/Effect_and_Cause) | M |
| 14 | **The well fills** and lifts her past painted walls | rides the water | the Stepped Well | already half built: add camera and sound | S |
| 15 | **The Watcher's shadow** crosses the whole frame while she holds still | hides | Watcher | Little Nightmares scale | S |
| 16 | **Inside the trunk**, the tree breathes; the screen swells with it | times glides | breath | INSIDE's breathing | M |
| 17 | **Letting the petal go:** she must release the button she has held | lets go | glide hand | interaction as feeling | S |
| 18 | **Morning from the crown:** every level's landmark visible, in colour | looks, slides down | all landmarks | Journey's arc | M |

**Cheapest and strongest (mine):** 14, 10, 2, 17, 1.

## D6. Sound opportunities across the chapters (22)

| # | Where | Sound | Purpose | Based on |
|---|---|---|---|---|
| 1 | All | footsteps by surface | weight, place | Lana's foley |
| 2 | All | landing soft or hard by fall height | feel | animation weight |
| 3 | All | stand still and the forest comes closer | reward patience | [Lana](https://www.asoundeffect.com/planet-of-lana-game-audio/) |
| 4 | All | usable things murmur from their side | guidance | positional audio |
| 5 | Ch1 | the grey heard before seen: birds stop first | warning | Limbo |
| 6 | Ch1 | the pattern bridge grows with wood creak along its length | cause and effect | positional audio |
| 7 | Ch1 | seed lamps take with a soft catch and a warm hum | feedback | [XAG 103](https://learn.microsoft.com/en-gb/gaming/accessibility/xbox-accessibility-guidelines/103): sound and picture together |
| 8 | Ch1 | vault echo | space | audio buses |
| 9 | Ch2 | river loud near, faint far, so it leads her | wayfinding | positional audio |
| 10 | Ch2, Water Stairs | each pool's note of water rising or draining, from that pool | shows what changed | Lana's tone puzzles |
| 11 | Ch2 | her own heartbeat and breath as air runs low, with the bubbles | danger | INSIDE breathing |
| 12 | Ch2 | the fish felt as a deep swell before it appears | scale | Limbo: sounds without a clear identity |
| 13 | Ch3 | bamboo creak pitch tells how far it is bent | aiming without a meter | Lana's tone puzzles |
| 14 | Ch3 | storm: a rising hiss before each gust | fairness | telegraphing |
| 15 | Ch3 | hoofbeats on wood, stone, water | speed, place | Lana's foley on real surfaces |
| 16 | Ch4, Night Garden | lit boughs hum faintly; dark ones are silent | readable light rule | Morkredd's clarity |
| 17 | Ch4 | shades announced by a falling hush | warning | |
| 18 | Ch5 | then: village life; now: wind in ruins. Switch at once | time without words | [Effect and Cause](https://en.wikipedia.org/wiki/Effect_and_Cause) |
| 19 | Ch5, Stepped Well | jars, voices without words grow as the water returns | story | environmental storytelling |
| 20 | Ch5 | the Watcher's three slow knocks of dead wood | tracking it unseen | Little Nightmares hide and seek |
| 21 | Ch6 | the tree's breath as the rhythm to jump by | puzzle cue | INSIDE audio-driven play |
| 22 | Ch6 end | the knock, then silence, then morning birds | the secret | your story's rule |

Note: her grandmother's knock is a story signal. **Never reuse it for hints or puzzles** beyond what the story already does.

## D7. Visual and audio improvements, ranked

Impact and size are **my estimates**.

| Rank | Improvement | Size | Impact |
|---|---|---|---|
| 1 | Footsteps and landings by surface | S | High |
| 2 | Positional sound and volume by distance | M | High |
| 3 | Separate volume sliders; listen-through and mix | S | High |
| 4 | Readability pass: path, hazards, touchables on a phone | M | High |
| 5 | Camera: show cause and effect in every puzzle (some do already) | S | High |
| 6 | Shake and slow-motion switches | S | Medium, high for some players |
| 7 | Re-record unlicensed voice lines | S | Required for sale |
| 8 | A light, colour and landmark script per level | M | High |
| 9 | Water, grass and birds react everywhere | M | Medium to high |
| 10 | Vault, well and trunk echo | S | Medium |
| 11 | Stand-still ambience | S | Medium |
| 12 | Pull-up, vine grip and swim stroke animation | M | Medium |
| 13 | Six strongest set pieces from D5 | L | High |
| 14 | Recorded Gond musicians and painter | L | High, and the right thing |
| 15 | New weather and seasons as new art | L | Low to medium |

## D8. Priority matrix

| | **Lower effort** | **Higher effort** |
|---|---|---|
| **Essential** | five-person test; footsteps; sliders; shake switch; show every puzzle result; re-record voice; licences and AI disclosure; phone test | readability pass; positional sound; grow the remaining chapters; cultural collaborators; fix clarity found in tests |
| **Optional polish** | echo; stand-still ambience; water rings; extra idles; lookout zooms | new weather and season art; companion animal; adaptive music layers; more set pieces; Gondi voice recording (valuable, but a project of its own) |

**Stop rule (mine):** nothing in the bottom row until three testers finish the game without help from you.

## Part 2 gaps

- I did not watch any GDC talk or play any of the studied games.
- No firm source for the boy's animation in INSIDE, for how Little Nightmares built its chases, or for Godot performance with many layers.
- Price and review evidence is thin; no study of cinematic platformer reviews found. I did not read Steam reviews themselves at scale.
- Gond house architecture rests on weak sources. Nothing has been checked by a Gond person.

---

## All sources (both parts)

### Games
- Planet of Lana: [Wikipedia](https://en.wikipedia.org/wiki/Planet_of_Lana) · [developers on puzzle design](https://news.xbox.com/en-us/2026/03/03/planet-of-lana-ii-puzzle-design/) · [length](https://sirusgaming.com/planet-of-lana-length-how-long-is-planet-of-lana) · [Escapist](https://escapistmagazine.com/?p=145028) · [CGMagazine](https://www.cgmagonline.com/review/game/planet-of-lana-xbox-series-x-review) · [GamesHub](https://www.gameshub.com/news/reviews/planet-of-lana-review-pc-xbox-2618850/)
- INSIDE: [Wikipedia](https://en.wikipedia.org/wiki/Inside_(video_game)) · [Gamepressure](https://www.gamepressure.com/editorials/19-great-one-night-games/inside/zf447) · [Metacritic users](https://legacy.prod.metacritic.com/game/pc/inside/user-reviews) · [TrueAchievements](https://www.trueachievements.com/game/Inside/reviews)
- Limbo: [Wikipedia](https://en.wikipedia.org/wiki/Limbo_(video_game)) · [Carlsen at GDC Europe](https://www.gamedeveloper.com/game-platforms/gdc-europe-i-limbo-i-s-carlsen-on-making-players-your-worst-enemy-and-your-best-friend) · [Gamezebo](https://www.gamezebo.com/reviews/limbo-review/) · [Nintendo Life](https://www.nintendolife.com/reviews/switch-eshop/limbo)
- Ori: [Wikipedia](https://en.wikipedia.org/wiki/Ori_and_the_Blind_Forest) · [SVG on length](https://www.svg.com/167607/how-long-does-it-take-to-beat-ori-and-the-blind-forest-definitive-edition) · [sequel Q&A](https://www.gamedeveloper.com/design/q-a-designing-the-gorgeous-metroidvania-i-ori-and-the-will-of-the-wisps-i-)
- GRIS: [Wikipedia](https://en.wikipedia.org/wiki/Gris) · [Push Square](https://www.pushsquare.com/guides/best-ps4-games-you-can-beat-in-a-day?page=2) · [GamesRadar](https://gamesradar.com/no-death-no-stress-the-indie-game-gris-is-taking-an-almost-impossible-approach-to-boss-fights) · [critique](https://medium.com/@shanemarkmoosa/a-measured-critique-of-gris-d5eec19ef527) · [Playlab review](https://blogs.tuni.fi/playlab/game-reviews/breathtakingly-beautifuland-boring-gris-review/)
- Little Nightmares: [Wikipedia](https://en.wikipedia.org/wiki/Little_Nightmares) · [length](https://www.gamepressure.com/little-nightmares/games-length/z4e870) · [Slant](https://www.slantmagazine.com/games/review/little-nightmares) · [Empire](https://empireonline.com/gaming/reviews/little-nightmares-review) · [GameSpot, sequel](https://GameSpot.com/reviews/little-nightmares-2-review/1900-6417641/) · [Tarsier interview](https://news.xbox.com/en-us/2021/03/12/little-nightmares-2-interview/) · [Unreal interview](https://www.unrealengine.com/developer-interviews/how-little-nightmares-ii-plumbs-the-depths-of-adolescent-angst)
- Celeste: [Wikipedia](https://en.wikipedia.org/wiki/Celeste_(video_game)) · [Vice](https://www.vice.com/en/article/celeste-difficulty-assist-mode) · [GDC talk, not watched](https://gdcvault.com/play/1024307/Level-Design-Workshop-Designing-Celeste) · [CBR on length](https://www.cbr.com/best-switch-games-you-can-beat-in-one-sitting/)
- Hollow Knight: [Wikipedia](https://en.wikipedia.org/wiki/Hollow_Knight) · [Team Cherry](https://www.pcgamer.com/how-to-design-a-great-metroidvania-map/) · [length](https://www.svg.com/398724/how-long-does-it-take-to-beat-hollow-knight) · [bench opinion](https://epiloguegaming.com/?p=7321)
- Braid: [Wikipedia](https://en.wikipedia.org/wiki/Braid_(video_game)) · [Blow at IndieCade](https://www.gamedeveloper.com/design/indiecade-inside-jonathan-blow-s-puzzle-design-process) · [GOG](https://www.gog.com/en/game/braid)
- Journey: [Wikipedia](https://en.wikipedia.org/wiki/Journey_(2012_video_game)) · [GDC recap](https://adventuregamers.com/article/designing_journey) · [Game Developer](https://www.gamedeveloper.com/audio/video-designing-a-new-emotional-experience-in-i-journey-i-)
- Ico: [Wikipedia](https://en.wikipedia.org/wiki/Ico) · [Game Informer on length](https://gameinformer.com/b/features/archive/2014/09/01/games-to-beat-in-a-day-ico) · [TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/YMMV/Ico) · [The Register](https://www.theregister.co.uk/2011/09/30/games_review_ico_and_shadow_of_the_colossus_collection?page=2)

### Designers and books
- [Hayashida](https://www.gamedeveloper.com/design/the-secret-to-i-mario-i-level-design) · [Ueda, Wikipedia](https://en.wikipedia.org/wiki/Fumito_Ueda) · [Ueda interview](https://www.gamedeveloper.com/game-platforms/q-a-parsing-fumito-ueda-s-creativity) · [Smith](https://niemanstoryboard.org/2011/01/14/harvey-smith-on-environmental-storytelling-and-embedding-narrative/) · [Worch](https://www.worch.com/2010/03/11/gdc-2010/) · [Worch and Smith slides](http://www.worch.com/files/gdc/What_Happened_Here_Web_Notes_Small.pdf) · [Cocoon](https://gamedeveloper.com/design/the-challenges-of-laying-worlds-upon-worlds-in-puzzle-game-cocoon) · [Blasphemous](https://gamedeveloper.com/design/how-i-blasphemous-i-level-design-iterates-on-classic-metroidvanias)
- [Schell slides](https://web.cs.wpi.edu/~rich/courses/imgd4000-d09/lectures/schell-GDC09.pdf) · [Koster slides](https://www.raphkoster.com/gaming/atof/theoryoffun.pdf) · [Koster, 10 years later](https://www.raphkoster.com/wp-content/uploads/2026/07/Theory-of-Fun-10-Years-Later.pdf) · [Swink article](https://www.gamedeveloper.com/design/principles-of-virtual-sensation) · [Game Feel review](https://lizengland.com/blog/review-game-feel-by-steve-swink/) · [Level Up! publisher page](https://www.oreilly.com/library/view/level-up-the/9780470688670) · [Boing Boing](https://boingboing.net/2009/03/27/gamedesign-lessons-f.html) · [Totten publisher page](https://www.routledge.com/Architectural-Approach-to-Level-Design-Second-edition/Totten/p/book/9781351116305) · [Totten excerpts](https://gamedeveloper.com/design/excerpts-from-an-architectural-approach-to-level-design) · [Totten on survival instincts](https://gamedeveloper.com/design/designing-better-levels-through-human-survival-instincts)

### Topics
- Length: [Animal Well](https://www.gamesradar.com/au/games/platformer/solo-dev-behind-breakout-metroidvania-hit-animal-well-says-his-game-has-256-encounters-but-he-had-to-cut-at-least-500-of-them-during-development/) · [How To Market A Game](https://howtomarketagame.com/?p=3075)
- Puzzles and elements: [Shady Part of Me](https://www.gamedeveloper.com/disciplines/playing-with-light-and-dark-in-the-ambitious-debut-i-shady-part-of-me-i-) · [Schim](https://www.gamedeveloper.com/art/considering-light-and-shadow-in-spirited-platformer-schim) · [Morkredd](https://80.lv/articles/morkredd-building-gameplay-with-shadows) · [Water Temple](https://gameinformer.com/b/news/archive/2009/11/29/aonuma-apologizes-for-water-temple) · [Iwata Asks](https://iwataasks.nintendo.com/interviews/3ds/zelda-ocarina-of-time/3/2) · [Dishonored 2](https://gamesradar.com/games/stealth/dishonored-2s-best-level-took-inspiration-from-bioshock-2s-time-traveling-story-moment-we-wanted-to-push-that-idea-a-bit-more) · [Effect and Cause](https://en.wikipedia.org/wiki/Effect_and_Cause)
- Companions: [escort missions](https://gamedeveloper.com/design/can-we-fix-escort-mission-game-design-) · [a good companion](https://gamedeveloper.com/design/a-good-companion---balancing-emotions-and-practicality-when-designing-companion-characters) · [Kotaku on Trico](https://kotaku.com/the-last-guardian-the-kotaku-review-1789666352) · [GamesRadar on Trico](https://gamesradar.com/the-last-guardians-trico-is-the-gamings-perfect-pet-and-a-truly-smart-piece-of-design)
- Secrets, failure, testing: [GamesRadar on collectibles](https://www.gamesradar.com/feathers-orbs-and-shame-how-modern-collectibles-have-failed-us-and-how-they-can-do-better) · [Game Developer on collectibles](https://gamedeveloper.com/design/collectibles-subtraction-by-addition) · [Juul](https://jesperjuul.net/text/fearoffailing/) · [Valve](https://cdn.fastly.steamstatic.com/apps/valve/2009/GDC2009_ValvesApproachToPlaytesting.pdf)
- Touch: [Apple](https://developer.apple.com/design/human-interface-guidelines/game-controls.md) · [Accessibility Guidelines](https://gameaccessibilityguidelines.com/?p=3181) · [Mikey Shorts](https://gamedeveloper.com/design/mikey-shorts-a-case-study-of-optimizing-controls-for-mobile-platformers) · [Descenders](https://www.gamedeveloper.com/game-platforms/deep-dive-creating-the-touch-controls-for-descenders-on-mobile)
- Gond art and community work: [Mongabay](https://india.mongabay.com/2024/03/converting-folklores-to-fine-art/) · [ThePrint](https://theprint.in/india/madhya-pradeshs-gond-painting-gets-gi-tag/1511637/) · [PARI](https://ruralindiaonline.org/articles/the-visual-storyteller-of-patangarh) · [MeMeraki](https://www.memeraki.com/blogs/posts/signature-patterns-in-gond) · [Google Arts and Culture](https://artsandculture.google.com/exhibit/bwICmTXLbX8iKQ) · [IJCRT paper](https://ijcrt.org/papers/IJCRT2605187.pdf) · [Never Alone postmortem](https://gamedeveloper.com/audio/postmortem-e-line-media-and-upper-one-games-i-never-alone-i-) · [NPR](https://www.npr.org/sections/codeswitch/2014/11/21/365791351/updating-centuries-old-folklore-with-puzzles-and-power-ups) · [GamesBeat](https://gamesbeat.com/never-alones-developers-want-to-usher-in-a-new-era-of-world-games/)

### Gaps in this research
- Books not read (section 5). No talks or videos watched.
- Lengths come from mixed sources; HowLongToBeat pages could not be opened.
- Several "disliked" points rest on a few reviews or on user comments, not surveys.
- Weak or no sources for wind puzzles, plant puzzles, and how Little Nightmares teaches.
- Some pages were seen only as search summaries, or blocked automated reading.
- Nothing here has been checked with a Gond artist or community member.

### Part 2
- Camera and set pieces: [Keren](https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers) · [Tarsier](https://gamedeveloper.com/design/crafting-the-bizarre-off-kilter-gameworld-of-i-little-nightmares-i-) · [Ori art, Xbox Wire](https://news.xbox.com/en-us/?p=4339) · [Planet of Lana art](https://gamedeveloper.com/business/exploring-the-art-and-animation-behind-hand-painted-odyssey-i-planet-of-lana-i-) · [Effect and Cause](https://en.wikipedia.org/wiki/Effect_and_Cause)
- Sound and music: [Limbo, Designing Sound](https://designingsound.org/2011/08/01/limbo-exclusive-interview-with-martin-stig-andersen/) · [Limbo, Game Developer](https://gamedeveloper.com/audio/-i-limbo-i-sound-design-ambiguity-is-the-key-to-atmosphere) · [INSIDE, MCV](https://mcvuk.com/?p=68239) · [INSIDE talk summary](https://gamedeveloper.com/audio/video-designing-the-audio-for-i-inside-i-a-game-that-listens) · [PC Gamer](https://pcgamer.com/inside-used-a-real-life-human-skull-to-create-its-music-and-sound) · [Coker, MCV](https://mcvuk.com/?p=69409) · [Planet of Lana audio](https://www.asoundeffect.com/planet-of-lana-game-audio/) · [Furukawa](https://lacedrecords.co/blogs/news/takeshi-furukawa-bet-big-on-bold-melodies-for-planet-of-lana) · [Godot audio buses](https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html) · [interactive](https://docs.godotengine.org/en/stable/classes/class_audiostreaminteractive.html) · [synchronised](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html)
- Animation and art: [12 principles, Cooper](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games) · [INSIDE talk listing](https://gdcvault.com/play/1024126/Huddle-up-Making-the-SPOILER) · [INSIDE lighting](https://blog.playdead.com/articles/the_lighting_of_inside/lighting_of_inside.html) · [Hollow Knight art](https://medium.com/3d-environmental-art/the-art-of-hollow-knight-f4c05dda3882) · [Godot 2D lights](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html)
- Polish and access: [Celeste forgiveness](https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html) · [XAG 103](https://learn.microsoft.com/en-gb/gaming/accessibility/xbox-accessibility-guidelines/103) · [XAG 117](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117) · [XAG 118](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/118)
- Selling: Steam pages for [Limbo](https://store.steampowered.com/app/48000/), [GRIS](https://store.steampowered.com/app/683320/), [Planet of Lana](https://store.steampowered.com/app/1608230/), [Little Nightmares](https://store.steampowered.com/app/424840/), [Ori](https://store.steampowered.com/app/387290/), [Celeste](https://store.steampowered.com/app/504230/), [INSIDE](https://store.steampowered.com/app/304430/) · [refunds](https://store.steampowered.com/steam_refunds/) · [AI disclosure](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/) · [review analysis](https://www.steampageanalyzer.com/blog/indie-horror-game-mistakes-steam-reviews) · [LN3 report](https://intoindiegames.com/features/news/little-nightmares-3-launched-to-nearly-23k-players-on-steam-with-mixed-reviews/) · [Zukowski](https://howtomarketagame.com/?p=1551) · [demos](https://www.gamesradar.com/games/valve-knows-it-i-know-it-and-you-need-to-know-it-steam-expert-tells-indie-devs-to-give-away-demos-because-actually-playing-a-game-beats-all-other-marketing) · [trailers](https://www.pcgamer.com/the-art-of-making-effective-game-trailers)
- Gond culture: [Knight, Pardhan](https://www2.oberlin.edu/faculty/rknight/pardhan.htm) · [Folkways FW 4028 notes](https://folkways-media.si.edu/docs/folkways/artwork/FW04028.pdf) · [UNESCO-ICHCAP](https://archive.unesco-ichcap.org/eng/ek/sub2017_2/pdf_file/handbook_cd7.pdf) · [IJIH](https://ijih.org/volumes/article/1045) · [WIPO Magazine](https://www.wipo.int/en/web/wipo-magazine/articles/working-ethically-with-indigenous-cultural-and-intellectual-property-australia-launches-new-protocols-55714) · [Local Contexts](https://localcontexts.org/labels/traditional-knowledge-labels/) · [Tribal Museum, Bhopal](https://mptribalmuseum.com/english) · [Adivasi Lok Kala Academy](https://www.wikipedia.org/wiki/Adivasi_Lok_Kala_Academy)
