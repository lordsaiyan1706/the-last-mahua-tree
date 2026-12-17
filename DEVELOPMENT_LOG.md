# Development Log

## 2026-12-17: Session 1: inspection, plan, Milestone 1 foundation

**Starting state:** empty git repository (no commits, no Unity project). No Unity Editor in
the development container, so this session could compile and unit-test, but not open or play the project.

**Done**
- Studied the concept sheet; wrote ART_BIBLE.md (reference analysis, palette, pattern vocabulary, layer/sorting structure, asset specs).
- Created the Unity 6 project skeleton (`Packages/manifest.json`, `ProjectVersion.txt`, folder structure, three assembly definitions).
- Movement core `MovementModel` (pure C#) + `MovementConfig`; `PlayerController` with slopes, walls, ceiling corner correction, one-way platforms with drop-through, moving platforms, climbing, swimming, locking, teleport, knockback.
- Input (code-defined actions, gamepad, legacy fallback), `PlayerAnimator`, `PlayerFeedback`.
- `CameraRig2D` + `CameraZone`; `ParallaxLayer`; `TerrainShape` (polygon terrain with generated mesh and grass edges).
- GameManager, LevelContext, save system, checkpoints, collectibles, health/hazards/kill zones, story trigger.
- UI: theme, factory, main menu, pause, settings, HUD with hearts/counters/pause button/toasts.
- Placeholder art generator (Python/Pillow): Traveller puppet with 11 animations (51 frames), forest tiles, props, parallax layers, Mahua hero tree, VFX, UI kit: 85 sprites + import manifest.
- Editor tooling: manifest-driven `MahuaArtImporter`; `Milestone1Builder` generates config, theme, animations, prefabs, MainMenu and MovementGym scenes and Build Settings.
- `Tools/CompileCheck/run.sh`: headless compile of runtime (player + editor defines) and editor assemblies against Unity reference assemblies; 18 NUnit movement tests.
- Docs: README, GDD, technical architecture, art bible, roadmap, known issues, asset register, this log.

**Verified:** all C# compiles (0 errors); 18/18 movement tests pass.
**Not verified:** anything that needs the Unity Editor (import, scene generation, Play Mode). See KNOWN_ISSUES.md.

**Bugs found & fixed:** jump-cut inaccuracy (tests), background blossoms confusable with collectibles (visual review), glow clipping, parallax/checkpoint ordering, water re-capture, staff angle.

**Next:** open in Unity 6, run the builder, play the gym, fix whatever the first open reveals, tune feel; then get the project lead's decisions on the [REVIEW] items before Milestone 2/3 story and tiger work.

## 2026-12-17: Session 2: Milestone 2, Chapter 1 forest level (first pass)

Still no Unity Editor in the container. Everything below compiles and was reviewed, but none
of it has been played.

**Done**
- Input: interact hold state; interact presses consumed only by the new `PlayerInteractor`.
- Interaction framework: `IInteractable`, `PlayerInteractor` (nearest target, floating prompt, tap and hold, `HoldStill`).
- Puzzles: `ISwitchable`, `SwitchSource` (persistent puzzle ids in the save), `Lever`, `PressurePlate`, `Gate`, `PushableBlock` (+ push support and a Push animation state in `PlayerController`), `PatternShrine` (hold to restore), `GrowingBridge`; `MovingPlatform` is now switchable.
- Wildlife: `FleeingAnimal` (deer), `BirdFlock`.
- Audio: `AudioManager` (pooled panned one-shots, ambience and music crossfade channels, saved volumes), `SoundLibrary`, `AmbiencePlayer`, `AmbientEmitter`; sounds hooked into footsteps, jump, land, splash, hurt, collectibles, checkpoints, puzzles, wildlife and UI buttons.
- Chapter flow: `ChapterExit`, `ChapterCompleteScreen`, `GameManager.CompleteChapter`/`CompletePuzzle`, `LevelContext` collectible totals, pause blocked during the card; New Journey now starts `Chapter01`.
- Art: `Tools/ArtGen/chapter1.py` (huts, bare Mahua, puzzle props, prompt, deer, birds) + Traveller Push frames: 118 sprites total.
- Audio: `Tools/AudioGen/generate_audio.py` (numpy synthesis; 25 deterministic WAVs).
- Builder: `Milestone1Builder` is now partial; menu renamed **Build All Content**; `Chapter01Builder` makes the sound library, 7 new prefabs and the Chapter01 scene (S1–S8, 5 checkpoints, 23 flowers, 3 feathers, camera zones, presence-beat placeholder disabled).
- Docs: README, GDD §5.3/5.4/§11, architecture, art bible, roadmap, known issues, asset register, this log; level map `docs/levels/chapter01_layout.png`.

**Verified:** C# compiles with 0 errors and 0 warnings (runtime with player and editor defines, plus the editor assembly); 18/18 movement tests pass; new art checked on a contact sheet; jump requirements of the layout checked against movement metrics; audio files checked for level/length/loop seams.
**Not verified:** everything in the Editor: scene generation, physics of pushing and gates, the feel and pacing of the level, audio mix. See KNOWN_ISSUES.md.

**Decisions:** URP switch deferred to the first Editor session (creating renderer assets blind risks a broken project). Levers are one-way. No AudioMixer until ducking is needed.

**Waiting on the project lead:** Chapter 1 captions, settlement depiction, shrine motif, the S7 presence beat (Baghdev rules), the bare-tree image.

**Next:** open in Unity, run Build All Content, play MovementGym then Chapter01 start to finish, fix and tune; then the URP switch.
