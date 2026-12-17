# Known Issues & Limitations

## Not yet verified (no Unity Editor available during development)
These parts compile and were reasoned through carefully, but have **never been run**:

| Area | What to check on first open |
|---|---|
| Project open | Package resolution for Unity 6000.0 (versions in `Packages/manifest.json`); Input System restart prompt |
| `Mahua Tree ▸ Build All Content` | Completes without errors; scenes appear in `Assets/Scenes`; Build Settings has MainMenu (0), Chapter01 (1), MovementGym (2); `Resources/SoundLibrary.asset` lists clips for every cue |
| Art import | Sprites import with the manifest's PPU/pivots (Traveller feet on the ground; branch top flush with its collider; 9-slice UI frames not stretched) |
| `TerrainShape` | Fill texture tiles seamlessly across neighbouring blocks; grass strips sit on the surface (tune `edgeLift`, default −0.1); LineRenderer tile rate (material texture scale 0.5) |
| Player physics | No jitter on moving logs or slopes; no snagging on block seams (terrain blocks touch side-to-side at x = 80, 93, 100 …); one-way branches; drop-through; ceiling corner slip |
| Climb / swim transitions | Vine-top hop lands on the wall top; jumping out of the pool reaches the bank; no flip-flopping between swim and air at the surface |
| Camera | Bounds, zones (vine wall, Mahua tree), parallax alignment after respawn at a checkpoint |
| UI | Fonts (built-in LegacyRuntime), layout at 16:9 and 16:10, gamepad navigation in menus, pause button click |
| Save | `progress.json` / `settings.json` in `Application.persistentDataPath`; Continue returns to the last checkpoint |
| Edit Mode tests | Run in the Unity Test Runner (they pass headlessly) |
| **Chapter 1: whole run** | New Journey → Chapter01 → reach the chapter-complete card; Continue → main menu; Continue again resumes at the last checkpoint |
| Lever + gate (S3) | Prompt appears on the root mass; gate slides up and disappears into the rock (gate sorts behind terrain); lever stays on after reload |
| Pushable block (S4, S6) | Push starts on contact, speed ≈ 2.4 u/s, Push animation; no jitter between player and block; block stops at curbs/lip/ledge; player can hop the curb and push it back; standing on the block and jumping reaches the 3.4 u ledge |
| Pressure plate (S6) | Opens on player or block, closes 0.15 s after leaving; gate shuts before you can run 6.6 u to it; gate never closes onto the player |
| Shrine + root bridge (S5) | Holding fills the pattern, releasing drains it, completion grows 14 segments left→right; bridge is solid; state restored after reload |
| Wildlife | Deer lift heads then flee and fade; hooves hidden by the grass edge; birds scatter when you cross the branch and return later |
| Audio | Ambience in menu and level; stream louder near the pool; footsteps not too frequent; sliders affect music/effects; UI click on buttons |
| Interact prompt | Floats above the nearest usable object; hidden while airborne, climbing or swimming |

## Limitations (known, by design for now)
- **Placeholder art.** All sprites are procedural (Python/Pillow). Palette, scale and layering follow the art bible; richness does not yet match the painted concept sheet.
- **Audio is placeholder** (synthesized noise and tones). No music yet. No AudioMixer: volumes are applied per channel in code; ducking comes with cinematics (M3).
- **Built-in renderer**: no 2D lights until the URP switch in Milestone 2.
- **Gameplay camera is custom**; Cinemachine not installed yet (planned for cinematics in M3).
- **Chapters button** on the main menu is still disabled; chapter completion is saved (`completedChapters`) but there is no chapter select until M4.
- **After Chapter 1 there is no Chapter 2:** Continue on the completion card returns to the main menu, and Continue from the menu resumes at Chapter 1's last checkpoint.
- **Interact prompt shows no key glyph** (a neutral icon). Device-specific glyphs come with rebinding (M6).
- **Puzzle state saves with the next save** (checkpoint, menu or quit), like collectibles. Pushable blocks are not saved; layouts put checkpoints so this never matters.
- **Levers are one-way** by design in Chapter 1.
- **Chapter 1 layout map** (`docs/levels/chapter01_layout.png`) is drawn from coordinates copied by hand from `Chapter01Builder`; it can drift if the builder changes.
- **Movement Gym is a test course**, not Chapter 1. Its world-space labels use the built-in font.
- **Fonts:** UI uses Unity's built-in font. A licensed display font (e.g. an OFL serif) should be chosen and assigned in `UiTheme`.
- **Settings ▸ Fullscreen** is applied only in builds, not in the Editor.
- **Compile check fidelity:** headless compilation uses Unity 2021.3/2021.1 reference assemblies and an old uGUI reference, plus a stub for `InputSystemUIInputModule`. A Unity-6-only API break would not be caught there.

## Bugs found and fixed during development
| Bug | Found by | Fix |
|---|---|---|
| Tap jump rose ~25 % higher than `minJumpHeight`; releasing mid-jump sometimes didn't shorten the arc | Unit tests (`TapJump_ReachesMinimumHeight`, `ReleasingMidJump_…`) | New jump-cut rule: on release, target apex = max(minHeight, risen + retention × remaining rise), retention ramps in over the first `minJumpHeight` |
| Background Mahua blossoms looked identical to collectible flowers | Visual mock-up review | Background blossoms are now small, dull, unlit marks |
| Collectible glow clipped into visible squares | Visual mock-up review | Smaller glow radius inside the canvas |
| Parallax layers would misalign when the camera snapped to a saved checkpoint before the layer's `Start` | Code review | Layers store the authored camera reference position |
| Jumping out of water would immediately re-enter swimming | Code review | Water capture is skipped while rising in normal mode |
| Staff leaned backwards in run/jump frames | Contact-sheet review | Corrected angle direction |
| Plate-and-gate puzzle could be solved by standing on the plate and sprinting to a slow-closing gate | Layout review (M2) | Plate moved 6.6 u from the gate; gate close speed 9 u/s |
| A pushed block could be wedged where the Traveller can't reach its other side (softlock) | Layout review (M2) | Curbs/lips with a vertical face on the block side and a ramp on the walking side |
| Lever knob clipped by the sprite edge; bare tree crown clipped at the top | Contact-sheet review (M2) | Wider lever canvas; shorter limbs |
| Interact presses were also consumed by the physics step and could be lost | Code review (M2) | Only `PlayerInteractor` consumes interact presses |

## Open questions (need the project lead)
See GAME_DESIGN_DOCUMENT.md items marked **[REVIEW]**: the Traveller's identity, Baghdev's
design and appearance rules, the cause of the forest's decline, the Storykeeper's and Bamboo
Guardian's roles, pattern motifs for restoration, and music sources. New in M2 (GDD §11):
Chapter 1 captions, the settlement depiction, the shrine motif, the S7 presence beat, the bare-tree image.
