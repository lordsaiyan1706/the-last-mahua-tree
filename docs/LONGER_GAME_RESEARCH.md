# Making The Last Mahua Tree a 3 to 4 hour game

Research only. No code, levels or game files were changed. Written 28 December 2026.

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

## 11. All sources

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
