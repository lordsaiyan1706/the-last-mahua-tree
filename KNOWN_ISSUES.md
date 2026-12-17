# Known Issues & Limitations

## Not yet verified (no Unity Editor available during development)
These parts compile and were reasoned through carefully, but have **never been run**:

| Area | What to check on first open |
|---|---|
| Project open | Package resolution for Unity 6000.0 (versions in `Packages/manifest.json`); Input System restart prompt |
| `Mahua Tree ▸ Build Milestone 1 Content` | Completes without errors; scenes appear in `Assets/Scenes`; Build Settings has MainMenu (0) and MovementGym (1) |
| Art import | Sprites import with the manifest's PPU/pivots (Traveller feet on the ground; branch top flush with its collider; 9-slice UI frames not stretched) |
| `TerrainShape` | Fill texture tiles seamlessly across neighbouring blocks; grass strips sit on the surface (tune `edgeLift`, default −0.1); LineRenderer tile rate (material texture scale 0.5) |
| Player physics | No jitter on moving logs or slopes; no snagging on block seams (terrain blocks touch side-to-side at x = 80, 93, 100 …); one-way branches; drop-through; ceiling corner slip |
| Climb / swim transitions | Vine-top hop lands on the wall top; jumping out of the pool reaches the bank; no flip-flopping between swim and air at the surface |
| Camera | Bounds, zones (vine wall, Mahua tree), parallax alignment after respawn at a checkpoint |
| UI | Fonts (built-in LegacyRuntime), layout at 16:9 and 16:10, gamepad navigation in menus, pause button click |
| Save | `progress.json` / `settings.json` in `Application.persistentDataPath`; Continue returns to the last checkpoint |
| Edit Mode tests | Run in the Unity Test Runner (they pass headlessly) |

## Limitations (known, by design for now)
- **Placeholder art.** All sprites are procedural (Python/Pillow). Palette, scale and layering follow the art bible; richness does not yet match the painted concept sheet.
- **No audio** yet (settings sliders for music/effects are saved but not wired to a mixer).
- **Built-in renderer**: no 2D lights until the URP switch in Milestone 2.
- **Gameplay camera is custom**; Cinemachine not installed yet (planned for cinematics in M3).
- **Chapters button** on the main menu is disabled until chapter completion exists (M4).
- **Movement Gym is a test course**, not Chapter 1. Its world-space labels use the built-in font.
- **Interact input** is bound but nothing uses it yet (interaction framework is M2).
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

## Open questions (need the project lead)
See GAME_DESIGN_DOCUMENT.md items marked **[REVIEW]**: the Traveller's identity, Baghdev's
design and appearance rules, the cause of the forest's decline, the Storykeeper's and Bamboo
Guardian's roles, pattern motifs for restoration, and music sources.
