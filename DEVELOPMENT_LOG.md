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
