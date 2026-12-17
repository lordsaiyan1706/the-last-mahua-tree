using System.Collections.Generic;
using System.IO;
using System.Linq;
using MahuaTree.CameraSystem;
using MahuaTree.Core;
using MahuaTree.Environment;
using MahuaTree.Gameplay;
using MahuaTree.Player;
using MahuaTree.UI;
using UnityEditor;
using UnityEditor.Animations;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace MahuaTree.EditorTools
{
    /// <summary>
    /// One-click generator for all game content, so the repository does not depend on
    /// hand-merged scene/prefab YAML:
    ///   Mahua Tree ▸ Build All Content
    /// Creates (or refreshes) the movement config, UI theme, sound library, Traveller
    /// animations + animator, prefabs, the MainMenu, Chapter01 and MovementGym scenes, and
    /// Build Settings. Chapter 1 lives in Chapter01Builder.cs (same partial class).
    /// Safe to re-run: tuning assets (MovementConfig, UiTheme, SoundLibrary entries) are never
    /// overwritten; generated scenes and prefabs are rebuilt in place (GUIDs are kept).
    /// </summary>
    public static partial class Milestone1Builder
    {
        const string Art = "Assets/Art";
        const string GymScenePath = "Assets/Scenes/Testing/MovementGym.unity";
        const string MenuScenePath = "Assets/Scenes/MainMenu/MainMenu.unity";
        const string ConfigPath = "Assets/Settings/TravellerMovement.asset";
        const string ThemePath = "Assets/Resources/UiTheme.asset";
        const string AnimFolder = "Assets/Animations/Traveller";
        const string ControllerPath = AnimFolder + "/Traveller.controller";

        // Sorting orders (Default sorting layer). See ART_BIBLE.md §8 "Depth & sorting".
        const int OrderSky = -100, OrderFar = -90, OrderMid = -80, OrderLandmark = -70, OrderLabels = -60;
        const int OrderTerrain = 0, OrderPlatforms = 4, OrderProps = 6, OrderPlayer = 10, OrderCollectibles = 20;
        const int OrderWater = 30, OrderParticles = 40, OrderForeground = 60;

        static readonly Color Night = new Color32(0x0E, 0x24, 0x23, 0xFF);
        static readonly Color Ivory = new Color32(0xE9, 0xD9, 0xB8, 0xFF);
        static readonly Color Mustard = new Color32(0xD6, 0xA2, 0x3C, 0xFF);

        sealed partial class Kit
        {
            public MovementConfig config;
            public RuntimeAnimatorController travellerController;
            public Material soil, grassEdge, particles;
            public GameObject traveller, flower, feather, checkpoint, branch, vine, log, thorns;
        }

        [MenuItem("Mahua Tree/Build All Content", priority = 0)]
        public static void BuildAll()
        {
            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;

            try
            {
                EditorUtility.DisplayProgressBar("Mahua Tree", "Importing art…", 0.05f);
                MahuaArtImporter.ReimportAll();
                EnsureFolders();

                var kit = new Kit();
                EditorUtility.DisplayProgressBar("Mahua Tree", "Settings & theme…", 0.15f);
                kit.config = EnsureMovementConfig();
                EnsureUiTheme();
                EnsureSoundLibrary();

                EditorUtility.DisplayProgressBar("Mahua Tree", "Traveller animations…", 0.3f);
                kit.travellerController = BuildTravellerAnimations();

                EditorUtility.DisplayProgressBar("Mahua Tree", "Materials & prefabs…", 0.45f);
                BuildMaterials(kit);
                BuildPrefabs(kit);
                BuildChapterPrefabs(kit);

                EditorUtility.DisplayProgressBar("Mahua Tree", "Main menu scene…", 0.55f);
                BuildMainMenuScene(kit);

                EditorUtility.DisplayProgressBar("Mahua Tree", "Movement gym scene…", 0.65f);
                BuildMovementGymScene(kit);

                EditorUtility.DisplayProgressBar("Mahua Tree", "Chapter 1 scene…", 0.8f);
                BuildChapter01Scene(kit);

                SetBuildScenes();
                AssetDatabase.SaveAssets();
                EditorSceneManager.OpenScene(Chapter01ScenePath);
                Debug.Log("Mahua Tree: content built. Press Play in Chapter01, or open MainMenu for the full flow.");
            }
            finally
            {
                EditorUtility.ClearProgressBar();
            }
        }

        // ------------------------------------------------------------------ Assets

        static void EnsureFolders()
        {
            foreach (var f in new[]
                     {
                         "Assets/Settings", "Assets/Resources", AnimFolder, "Assets/Materials", "Assets/Prefabs/Player",
                         "Assets/Prefabs/Gameplay", "Assets/Prefabs/Environment", "Assets/Scenes/Testing", "Assets/Scenes/MainMenu",
                         "Assets/Prefabs/Puzzles", "Assets/Prefabs/Wildlife", "Assets/Scenes/Chapter01",
                     })
                EnsureFolder(f);
        }

        static void EnsureFolder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            string parent = Path.GetDirectoryName(path)?.Replace('\\', '/');
            if (!string.IsNullOrEmpty(parent)) EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, Path.GetFileName(path));
        }

        static Sprite S(string relative)
        {
            var sprite = AssetDatabase.LoadAssetAtPath<Sprite>($"{Art}/{relative}");
            if (sprite == null) Debug.LogWarning($"Mahua Tree: missing sprite {Art}/{relative} (run Tools/ArtGen/generate_all.py).");
            return sprite;
        }

        static MovementConfig EnsureMovementConfig()
        {
            var cfg = AssetDatabase.LoadAssetAtPath<MovementConfig>(ConfigPath);
            if (cfg != null) return cfg;
            cfg = ScriptableObject.CreateInstance<MovementConfig>();
            AssetDatabase.CreateAsset(cfg, ConfigPath);
            return cfg;
        }

        static void EnsureUiTheme()
        {
            var theme = AssetDatabase.LoadAssetAtPath<UiTheme>(ThemePath);
            bool created = theme == null;
            if (created) theme = ScriptableObject.CreateInstance<UiTheme>();

            // Only fill empty slots so artist overrides survive re-runs.
            theme.panel = theme.panel ? theme.panel : S("UI/panel_frame.png");
            theme.button = theme.button ? theme.button : S("UI/button_frame.png");
            theme.pill = theme.pill ? theme.pill : S("UI/pill_frame.png");
            theme.heartFull = theme.heartFull ? theme.heartFull : S("UI/heart_full.png");
            theme.heartEmpty = theme.heartEmpty ? theme.heartEmpty : S("UI/heart_empty.png");
            theme.flowerIcon = theme.flowerIcon ? theme.flowerIcon : S("UI/icon_flower.png");
            theme.featherIcon = theme.featherIcon ? theme.featherIcon : S("UI/icon_feather.png");
            theme.pauseIcon = theme.pauseIcon ? theme.pauseIcon : S("UI/icon_pause.png");
            theme.divider = theme.divider ? theme.divider : S("UI/divider.png");
            theme.sliderTrack = theme.sliderTrack ? theme.sliderTrack : S("UI/slider_track.png");
            theme.sliderFill = theme.sliderFill ? theme.sliderFill : S("UI/slider_fill.png");
            theme.sliderKnob = theme.sliderKnob ? theme.sliderKnob : S("UI/slider_knob.png");
            theme.toggleBox = theme.toggleBox ? theme.toggleBox : S("UI/toggle_box.png");
            theme.toggleCheck = theme.toggleCheck ? theme.toggleCheck : S("UI/toggle_check.png");
            theme.menuTree = theme.menuTree ? theme.menuTree : S("Environments/Forest/mahua_tree_hero.png");

            if (created) AssetDatabase.CreateAsset(theme, ThemePath);
            else EditorUtility.SetDirty(theme);
        }

        static RuntimeAnimatorController BuildTravellerAnimations()
        {
            var manifest = MahuaArtImporter.LoadManifest();
            var clips = new Dictionary<string, AnimationClip>();

            foreach (var anim in manifest.animations)
            {
                var frames = new List<Sprite>();
                for (int i = 0; i < anim.frames; i++)
                    frames.Add(S($"Characters/Traveller/{anim.name}/traveller_{anim.name.ToLowerInvariant()}_{i:00}.png"));
                if (frames.Any(f => f == null)) continue;

                string path = $"{AnimFolder}/Traveller_{anim.name}.anim";
                var clip = AssetDatabase.LoadAssetAtPath<AnimationClip>(path);
                bool isNew = clip == null;
                if (isNew) clip = new AnimationClip();
                clip.ClearCurves();
                clip.frameRate = anim.fps;

                var binding = EditorCurveBinding.PPtrCurve("", typeof(SpriteRenderer), "m_Sprite");
                int count = frames.Count + (anim.loop ? 1 : 0);
                var keys = new ObjectReferenceKeyframe[count];
                for (int i = 0; i < count; i++)
                    keys[i] = new ObjectReferenceKeyframe { time = i / anim.fps, value = frames[i % frames.Count] };
                AnimationUtility.SetObjectReferenceCurve(clip, binding, keys);

                var settings = AnimationUtility.GetAnimationClipSettings(clip);
                settings.loopTime = anim.loop;
                AnimationUtility.SetAnimationClipSettings(clip, settings);

                if (isNew) AssetDatabase.CreateAsset(clip, path);
                else EditorUtility.SetDirty(clip);
                clips[anim.name] = clip;
            }

            var controller = AssetDatabase.LoadAssetAtPath<AnimatorController>(ControllerPath);
            if (controller == null) controller = AnimatorController.CreateAnimatorControllerAtPath(ControllerPath);
            var sm = controller.layers[0].stateMachine;
            foreach (var s in sm.states.ToArray()) sm.RemoveState(s.state);

            // One state per PlayerAnimState; PlayerAnimator plays them by name (no transition graph).
            foreach (var name in System.Enum.GetNames(typeof(PlayerAnimState)))
            {
                var state = sm.AddState(name);
                if (clips.TryGetValue(name, out var clip)) state.motion = clip;
                else Debug.LogWarning($"Mahua Tree: no clip for animation state '{name}'.");
                if (name == nameof(PlayerAnimState.Idle)) sm.defaultState = state;
            }
            EditorUtility.SetDirty(controller);
            return controller;
        }

        static void BuildMaterials(Kit kit)
        {
            kit.soil = EnsureMaterial("Assets/Materials/TerrainSoil.mat", $"{Art}/Tilesets/Forest/soil_fill.png", Vector2.one);
            kit.grassEdge = EnsureMaterial("Assets/Materials/TerrainGrassEdge.mat", $"{Art}/Tilesets/Forest/grass_top.png", new Vector2(0.5f, 1f));
            kit.particles = EnsureMaterial("Assets/Materials/ParticleSoftDot.mat", $"{Art}/VFX/soft_dot.png", Vector2.one);
        }

        static Material EnsureMaterial(string path, string texturePath, Vector2 scale)
        {
            var mat = AssetDatabase.LoadAssetAtPath<Material>(path);
            var shader = Shader.Find("Sprites/Default");
            if (mat == null)
            {
                mat = new Material(shader);
                AssetDatabase.CreateAsset(mat, path);
            }
            mat.shader = shader;
            mat.mainTexture = AssetDatabase.LoadAssetAtPath<Texture2D>(texturePath);
            mat.mainTextureScale = scale;
            EditorUtility.SetDirty(mat);
            return mat;
        }

        // ------------------------------------------------------------------ Prefabs

        static void BuildPrefabs(Kit kit)
        {
            kit.traveller = SavePrefab(BuildTraveller(kit), "Assets/Prefabs/Player/Traveller.prefab");
            kit.flower = SavePrefab(BuildCollectible("MahuaFlower", S("Props/Collectibles/mahua_flower.png"), CollectibleKind.MahuaFlower, kit),
                "Assets/Prefabs/Gameplay/MahuaFlower.prefab");
            kit.feather = SavePrefab(BuildCollectible("Feather", S("Props/Collectibles/feather.png"), CollectibleKind.Feather, kit),
                "Assets/Prefabs/Gameplay/Feather.prefab");
            kit.checkpoint = SavePrefab(BuildCheckpoint(kit), "Assets/Prefabs/Gameplay/Checkpoint.prefab");
            kit.branch = SavePrefab(BuildBranch(4f), "Assets/Prefabs/Environment/BranchPlatform.prefab");
            kit.vine = SavePrefab(BuildVine(6f), "Assets/Prefabs/Environment/Vine.prefab");
            kit.log = SavePrefab(BuildLog(), "Assets/Prefabs/Environment/MovingLog.prefab");
            kit.thorns = SavePrefab(BuildThorns(3f), "Assets/Prefabs/Environment/Thorns.prefab");
        }

        static GameObject SavePrefab(GameObject go, string path)
        {
            var prefab = PrefabUtility.SaveAsPrefabAsset(go, path);
            Object.DestroyImmediate(go);
            return prefab;
        }

        static void Set(Object target, string field, Object value)
        {
            var so = new SerializedObject(target);
            var p = so.FindProperty(field);
            if (p == null) { Debug.LogError($"Mahua Tree: no field '{field}' on {target.GetType().Name}"); return; }
            p.objectReferenceValue = value;
            so.ApplyModifiedPropertiesWithoutUndo();
        }

        static GameObject BuildTraveller(Kit kit)
        {
            var root = new GameObject("Traveller");
            var body = root.AddComponent<Rigidbody2D>();
            body.gravityScale = 0f;
            body.freezeRotation = true;
            body.interpolation = RigidbodyInterpolation2D.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode2D.Continuous;
            var capsule = root.AddComponent<CapsuleCollider2D>();
            capsule.direction = CapsuleDirection2D.Vertical;
            capsule.size = new Vector2(0.5f, 1.28f);
            capsule.offset = new Vector2(0f, 0.66f);
            root.AddComponent<PlayerInputReader>();
            var controller = root.AddComponent<PlayerController>();
            Set(controller, "config", kit.config);

            var visual = new GameObject("Visual");
            visual.transform.SetParent(root.transform, false);
            var sr = visual.AddComponent<SpriteRenderer>();
            sr.sprite = S("Characters/Traveller/Idle/traveller_idle_00.png");
            sr.sortingOrder = OrderPlayer;
            var animator = visual.AddComponent<Animator>();
            animator.runtimeAnimatorController = kit.travellerController;

            var health = root.AddComponent<PlayerHealth>();
            Set(health, "flashRenderer", sr);

            var anim = root.AddComponent<PlayerAnimator>();
            Set(anim, "controller", controller);
            Set(anim, "animator", animator);
            Set(anim, "spriteRenderer", sr);
            Set(anim, "visualRoot", visual.transform);

            var dust = CreateParticles("Dust", root.transform, kit.particles, new Color32(0xC2, 0x8B, 0x38, 0xB0), burstOnly: true);
            dust.transform.localPosition = new Vector3(0f, 0.05f, 0f);
            var dm = dust.main;
            dm.startLifetime = new ParticleSystem.MinMaxCurve(0.3f, 0.55f);
            dm.startSpeed = new ParticleSystem.MinMaxCurve(0.6f, 2.2f);
            dm.startSize = new ParticleSystem.MinMaxCurve(0.12f, 0.28f);
            dm.gravityModifier = -0.05f;
            var dshape = dust.shape;
            dshape.shapeType = ParticleSystemShapeType.Cone;
            dshape.angle = 70f;
            dshape.radius = 0.2f;
            dust.transform.localRotation = Quaternion.Euler(-90f, 0f, 0f);

            var splash = CreateParticles("Splash", root.transform, kit.particles, new Color32(0xE9, 0xD9, 0xB8, 0xD0), burstOnly: true);
            splash.transform.localPosition = new Vector3(0f, 0.6f, 0f);
            var sm = splash.main;
            sm.startLifetime = new ParticleSystem.MinMaxCurve(0.4f, 0.8f);
            sm.startSpeed = new ParticleSystem.MinMaxCurve(2f, 4.5f);
            sm.startSize = new ParticleSystem.MinMaxCurve(0.08f, 0.2f);
            sm.gravityModifier = 0.9f;
            var sshape = splash.shape;
            sshape.shapeType = ParticleSystemShapeType.Cone;
            sshape.angle = 30f;
            sshape.radius = 0.3f;
            splash.transform.localRotation = Quaternion.Euler(-90f, 0f, 0f);

            var feedback = root.AddComponent<PlayerFeedback>();
            Set(feedback, "controller", controller);
            Set(feedback, "dust", dust);
            Set(feedback, "splash", splash);

            // Interact prompt floats over whatever the Traveller can use (positioned by PlayerInteractor).
            var prompt = new GameObject("InteractPrompt").AddComponent<SpriteRenderer>();
            prompt.transform.SetParent(root.transform, false);
            prompt.sprite = S("UI/interact_prompt.png");
            prompt.sortingOrder = OrderForeground - 1;
            prompt.color = new Color(1f, 1f, 1f, 0f);
            prompt.transform.localScale = Vector3.one * 0.8f;
            root.AddComponent<PlayerInteractor>().EditorSetup(prompt);
            return root;
        }

        static ParticleSystem CreateParticles(string name, Transform parent, Material material, Color color, bool burstOnly)
        {
            var go = new GameObject(name);
            go.transform.SetParent(parent, false);
            var ps = go.AddComponent<ParticleSystem>();
            ps.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            var main = ps.main;
            main.playOnAwake = !burstOnly;
            main.loop = !burstOnly;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            main.startColor = color;
            main.maxParticles = 200;
            var emission = ps.emission;
            emission.enabled = !burstOnly;
            var col = ps.colorOverLifetime;
            col.enabled = true;
            var grad = new Gradient();
            grad.SetKeys(new[] { new GradientColorKey(Color.white, 0f), new GradientColorKey(Color.white, 1f) },
                new[] { new GradientAlphaKey(0f, 0f), new GradientAlphaKey(1f, 0.15f), new GradientAlphaKey(0f, 1f) });
            col.color = grad;
            var renderer = go.GetComponent<ParticleSystemRenderer>();
            renderer.sharedMaterial = material;
            renderer.sortingOrder = OrderParticles;
            return ps;
        }

        static GameObject BuildCollectible(string name, Sprite sprite, CollectibleKind kind, Kit kit)
        {
            var root = new GameObject(name);
            var col = root.AddComponent<CircleCollider2D>();
            col.isTrigger = true;
            col.radius = 0.4f;
            var visual = new GameObject("Visual");
            visual.transform.SetParent(root.transform, false);
            var sr = visual.AddComponent<SpriteRenderer>();
            sr.sprite = sprite;
            sr.sortingOrder = OrderCollectibles;
            visual.transform.localScale = Vector3.one * (kind == CollectibleKind.Feather ? 0.9f : 0.85f);
            var c = root.AddComponent<Collectible>();
            c.EditorSetup("", kind, visual.transform);
            return root;
        }

        static GameObject BuildCheckpoint(Kit kit)
        {
            var root = new GameObject("Checkpoint");
            var box = root.AddComponent<BoxCollider2D>();
            box.isTrigger = true;
            box.size = new Vector2(1.2f, 3f);
            box.offset = new Vector2(0f, 1.5f);
            var marker = new GameObject("Marker");
            marker.transform.SetParent(root.transform, false);
            var sr = marker.AddComponent<SpriteRenderer>();
            var inactive = S("Props/Forest/checkpoint_stone_inactive.png");
            sr.sprite = inactive;
            sr.sortingOrder = OrderProps;
            var spawn = new GameObject("Spawn").transform;
            spawn.SetParent(root.transform, false);
            spawn.localPosition = new Vector3(0.9f, 0.05f, 0f);

            var burst = CreateParticles("ActivateBurst", root.transform, kit.particles, Mustard, burstOnly: true);
            burst.transform.localPosition = new Vector3(0f, 0.9f, 0f);
            var main = burst.main;
            main.startLifetime = new ParticleSystem.MinMaxCurve(0.6f, 1.2f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(0.5f, 2.5f);
            main.startSize = new ParticleSystem.MinMaxCurve(0.1f, 0.25f);
            main.gravityModifier = -0.1f;
            var em = burst.emission;
            em.enabled = true;
            em.rateOverTime = 0f;
            em.SetBursts(new[] { new ParticleSystem.Burst(0f, 28) });
            main.playOnAwake = false;
            var shape = burst.shape;
            shape.shapeType = ParticleSystemShapeType.Circle;
            shape.radius = 0.4f;

            var cp = root.AddComponent<Checkpoint>();
            cp.EditorSetup("", spawn, sr, inactive, S("Props/Forest/checkpoint_stone_active.png"));
            Set(cp, "activateBurst", burst);
            return root;
        }

        static GameObject BuildBranch(float width)
        {
            var root = new GameObject("BranchPlatform");
            var sr = root.AddComponent<SpriteRenderer>();
            sr.sprite = S("Tilesets/Forest/branch_platform.png");
            sr.drawMode = SpriteDrawMode.Tiled;
            sr.sortingOrder = OrderPlatforms;
            var box = root.AddComponent<BoxCollider2D>();
            box.usedByEffector = true;
            var effector = root.AddComponent<PlatformEffector2D>();
            effector.useOneWay = true;
            effector.surfaceArc = 170f;
            effector.useSideFriction = false;
            SizeBranch(root, width);
            return root;
        }

        static void SizeBranch(GameObject go, float width)
        {
            var sr = go.GetComponent<SpriteRenderer>();
            sr.size = new Vector2(width, 56f / 128f);
            var box = go.GetComponent<BoxCollider2D>();
            box.size = new Vector2(width - 0.1f, 0.24f);
            box.offset = new Vector2(0f, -0.12f);
        }

        static GameObject BuildVine(float height)
        {
            var root = new GameObject("Vine");
            var sr = root.AddComponent<SpriteRenderer>();
            sr.sprite = S("Props/Forest/vine.png");
            sr.drawMode = SpriteDrawMode.Tiled;
            sr.sortingOrder = OrderProps;
            var box = root.AddComponent<BoxCollider2D>();
            box.isTrigger = true;
            root.AddComponent<Climbable>();
            SizeVine(root, height);
            return root;
        }

        static void SizeVine(GameObject go, float height)
        {
            go.GetComponent<SpriteRenderer>().size = new Vector2(0.75f, height);
            var box = go.GetComponent<BoxCollider2D>();
            box.size = new Vector2(0.9f, height);
        }

        static GameObject BuildLog()
        {
            var root = new GameObject("MovingLog");
            var rb = root.AddComponent<Rigidbody2D>();
            rb.bodyType = RigidbodyType2D.Kinematic;
            rb.interpolation = RigidbodyInterpolation2D.Interpolate;
            var sr = root.AddComponent<SpriteRenderer>();
            sr.sprite = S("Props/Forest/log_platform.png");
            sr.sortingOrder = OrderPlatforms;
            var box = root.AddComponent<BoxCollider2D>();
            box.size = new Vector2(2.8f, 0.36f);
            box.offset = new Vector2(0f, -0.18f);
            root.AddComponent<MovingPlatform>();
            return root;
        }

        static GameObject BuildThorns(float width)
        {
            var root = new GameObject("Thorns");
            var sr = root.AddComponent<SpriteRenderer>();
            sr.sprite = S("Props/Forest/thorns.png");
            sr.drawMode = SpriteDrawMode.Tiled;
            sr.sortingOrder = OrderProps;
            var box = root.AddComponent<BoxCollider2D>();
            box.isTrigger = true;
            root.AddComponent<Hazard>();
            SizeThorns(root, width);
            return root;
        }

        static void SizeThorns(GameObject go, float width)
        {
            go.GetComponent<SpriteRenderer>().size = new Vector2(width, 0.5f);
            var box = go.GetComponent<BoxCollider2D>();
            box.size = new Vector2(width - 0.2f, 0.3f);
            box.offset = new Vector2(0f, 0.17f);
        }

        // ------------------------------------------------------------------ Scene helpers

        static GameObject Place(GameObject prefab, Vector2 position, Transform parent)
        {
            var go = (GameObject)PrefabUtility.InstantiatePrefab(prefab, parent);
            go.transform.position = position;
            return go;
        }

        /// <summary>Persist script changes on a prefab instance as overrides (otherwise they can be lost on save).</summary>
        static void Record(GameObject instance)
        {
            foreach (var c in instance.GetComponentsInChildren<Component>(true))
                if (c != null) PrefabUtility.RecordPrefabInstancePropertyModifications(c);
        }

        static Transform Group(string name)
        {
            return new GameObject(name).transform;
        }

        static TerrainShape Terrain(string name, Transform parent, Kit kit, params Vector2[] worldPoints)
        {
            var go = new GameObject(name, typeof(MeshFilter), typeof(MeshRenderer), typeof(PolygonCollider2D), typeof(TerrainShape));
            go.transform.SetParent(parent, false);
            go.GetComponent<MeshRenderer>().sharedMaterial = kit.soil;
            var shape = go.GetComponent<TerrainShape>();
            shape.points = worldPoints;
            shape.edgeMaterial = kit.grassEdge;
            shape.sortingOrder = OrderTerrain;
            shape.Rebuild();
            return shape;
        }

        /// <summary>Axis-aligned ground block from x0..x1 with its top at <paramref name="top"/>.</summary>
        static TerrainShape Block(Transform parent, Kit kit, float x0, float x1, float top, float bottom = -7f)
        {
            return Terrain($"Ground_{x0:0}_{x1:0}", parent, kit,
                new Vector2(x0, top), new Vector2(x1, top), new Vector2(x1, bottom), new Vector2(x0, bottom));
        }

        static SpriteRenderer Layer(string name, Transform parent, Sprite sprite, Vector2 factor, int order, Vector2 position,
            float scale, float width, Vector2 cameraReference)
        {
            var go = new GameObject(name);
            go.transform.SetParent(parent, false);
            go.transform.position = position;
            go.transform.localScale = Vector3.one * scale;
            var sr = go.AddComponent<SpriteRenderer>();
            sr.sprite = sprite;
            sr.sortingOrder = order;
            if (sprite != null)
            {
                sr.drawMode = SpriteDrawMode.Tiled;
                sr.size = new Vector2(width / scale, sprite.bounds.size.y);
            }
            var layer = go.AddComponent<ParallaxLayer>();
            layer.factor = factor;
            layer.SetReference(cameraReference);
            return sr;
        }

        static void ForestBackdrop(Transform parent, float centerX, float width, float groundY, Vector2 cam)
        {
            Layer("Sky", parent, S("Backgrounds/Forest/bg_0_sky.png"), new Vector2(0.97f, 0.92f), OrderSky,
                new Vector2(centerX, groundY + 6f), 1.7f, width, cam);
            Layer("FarTrees", parent, S("Backgrounds/Forest/bg_1_far_trees.png"), new Vector2(0.82f, 0.6f), OrderFar,
                new Vector2(centerX, groundY + 3.4f), 1.0f, width, cam);
            Layer("MidTrees", parent, S("Backgrounds/Forest/bg_2_mid_trees.png"), new Vector2(0.55f, 0.35f), OrderMid,
                new Vector2(centerX, groundY + 4.2f), 1.25f, width, cam);
        }

        static void Motes(Transform cameraTransform, Kit kit)
        {
            var ps = CreateParticles("ForestMotes", cameraTransform, kit.particles, new Color32(0xD6, 0xA2, 0x3C, 0xC0), burstOnly: false);
            ps.transform.localPosition = new Vector3(0f, 0f, 10f);
            var main = ps.main;
            main.startLifetime = new ParticleSystem.MinMaxCurve(5f, 9f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(0.05f, 0.25f);
            main.startSize = new ParticleSystem.MinMaxCurve(0.05f, 0.14f);
            main.gravityModifier = -0.01f;
            main.maxParticles = 120;
            var em = ps.emission;
            em.rateOverTime = 10f;
            var shape = ps.shape;
            shape.shapeType = ParticleSystemShapeType.Box;
            shape.scale = new Vector3(24f, 13f, 1f);
            var noise = ps.noise;
            noise.enabled = true;
            noise.strength = 0.25f;
            noise.frequency = 0.25f;
            ps.Play();
        }

        static Camera CreateCamera(Vector3 position, float size)
        {
            var go = new GameObject("Main Camera") { tag = "MainCamera" };
            go.transform.position = position;
            var cam = go.AddComponent<Camera>();
            cam.orthographic = true;
            cam.orthographicSize = size;
            cam.clearFlags = CameraClearFlags.SolidColor;
            cam.backgroundColor = Night;
            cam.nearClipPlane = 0.1f;
            cam.farClipPlane = 100f;
            go.AddComponent<AudioListener>();
            return cam;
        }

        static void Label(Transform parent, string text, Vector2 position, float size = 1f)
        {
            var go = new GameObject("Label_" + text.Split('\n')[0]);
            go.transform.SetParent(parent, false);
            go.transform.position = position;
            var tm = go.AddComponent<TextMesh>();
            tm.text = text;
            tm.font = UiFactory.DefaultFont;
            tm.fontSize = 64;
            tm.characterSize = 0.06f * size;
            tm.anchor = TextAnchor.MiddleCenter;
            tm.alignment = TextAlignment.Center;
            tm.color = new Color(Ivory.r, Ivory.g, Ivory.b, 0.55f);
            var mr = go.GetComponent<MeshRenderer>();
            mr.sharedMaterial = tm.font.material;
            mr.sortingOrder = OrderLabels;
        }

        static void SaveScene(Scene scene, string path)
        {
            EditorSceneManager.MarkSceneDirty(scene);
            EditorSceneManager.SaveScene(scene, path);
        }

        // ------------------------------------------------------------------ Main menu

        static void BuildMainMenuScene(Kit kit)
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

            var cam = CreateCamera(new Vector3(0f, 3.2f, -10f), 6f);
            cam.gameObject.AddComponent<CameraDrift>();
            Motes(cam.transform, kit);

            var world = Group("World");
            Vector2 camRef = cam.transform.position;
            ForestBackdrop(world, 0f, 120f, -1.5f, camRef);

            var tree = new GameObject("MahuaTree").AddComponent<SpriteRenderer>();
            tree.transform.SetParent(world, false);
            tree.transform.position = new Vector3(5.2f, -1.7f, 0f);
            tree.transform.localScale = Vector3.one;
            tree.sprite = S("Environments/Forest/mahua_tree_hero.png");
            tree.sortingOrder = OrderLandmark;

            Block(world, kit, -40f, 40f, -1.5f, -12f);

            // The Traveller, idling and looking toward the tree.
            var traveller = new GameObject("TravellerIdle");
            traveller.transform.SetParent(world, false);
            traveller.transform.position = new Vector3(0.6f, -1.5f, 0f);
            var sr = traveller.AddComponent<SpriteRenderer>();
            sr.sprite = S("Characters/Traveller/Idle/traveller_idle_00.png");
            sr.sortingOrder = OrderPlayer;
            traveller.AddComponent<Animator>().runtimeAnimatorController = kit.travellerController;

            var fg = Layer("ForegroundFoliage", world, S("Backgrounds/Forest/fg_foliage.png"), new Vector2(-0.2f, 1f), OrderForeground,
                new Vector2(0f, 3.2f - 7.6f), 0.6f, 120f, camRef);
            fg.color = new Color(1f, 1f, 1f, 0.95f);

            new GameObject("MainMenu").AddComponent<MainMenuController>();
            var amb = new GameObject("Ambience").AddComponent<MahuaTree.Audio.AmbiencePlayer>();
            amb.ambience = AssetDatabase.LoadAssetAtPath<AudioClip>(ForestAmbiencePath);
            amb.ambienceVolume = 0.4f;
            SaveScene(scene, MenuScenePath);
        }

        // ------------------------------------------------------------------ Movement gym

        static void BuildMovementGymScene(Kit kit)
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            const string sceneName = "MovementGym";

            var cam = CreateCamera(new Vector3(-6f, 1.4f, -10f), 6f);
            var rig = cam.gameObject.AddComponent<CameraRig2D>();
            var rigSo = new SerializedObject(rig);
            rigSo.FindProperty("worldBounds").rectValue = new Rect(-14f, -8f, 203f, 30f);
            rigSo.ApplyModifiedPropertiesWithoutUndo();
            Motes(cam.transform, kit);

            var backdrop = Group("Backdrop");
            Vector2 camRef = cam.transform.position;
            ForestBackdrop(backdrop, 85f, 260f, -1f, camRef);
            // Foreground follows the camera vertically (factor y = 1) so it only ever frames the bottom edge
            // of the screen and can never hide the Traveller, whatever height the action is at.
            var fg = Layer("ForegroundFoliage", backdrop, S("Backgrounds/Forest/fg_foliage.png"), new Vector2(-0.15f, 1f), OrderForeground,
                new Vector2(85f, 1.4f - 7.6f), 0.6f, 300f, camRef);
            fg.color = new Color(1f, 1f, 1f, 0.95f);

            var ground = Group("Terrain");
            var props = Group("Props");
            var pickups = Group("Collectibles");
            var labels = Group("Labels");
            var zones = Group("Zones");

            int flowerIndex = 0, featherIndex = 0, checkpointIndex = 0;
            void Flower(float x, float y)
            {
                var go = Place(kit.flower, new Vector2(x, y), pickups);
                go.GetComponent<Collectible>().EditorSetup($"{sceneName}.flower.{flowerIndex++:00}", CollectibleKind.MahuaFlower,
                    go.transform.Find("Visual"));
                Record(go);
            }
            void Feather(float x, float y)
            {
                var go = Place(kit.feather, new Vector2(x, y), pickups);
                go.GetComponent<Collectible>().EditorSetup($"{sceneName}.feather.{featherIndex++:00}", CollectibleKind.Feather,
                    go.transform.Find("Visual"));
                Record(go);
            }
            void CheckpointAt(float x, float y)
            {
                var go = Place(kit.checkpoint, new Vector2(x, y), props);
                var cp = go.GetComponent<Checkpoint>();
                var marker = go.transform.Find("Marker").GetComponent<SpriteRenderer>();
                cp.EditorSetup($"{sceneName}.cp.{checkpointIndex++:00}", go.transform.Find("Spawn"), marker,
                    S("Props/Forest/checkpoint_stone_inactive.png"), S("Props/Forest/checkpoint_stone_active.png"));
                Record(go);
            }
            void Branch(float x0, float x1, float y)
            {
                var go = Place(kit.branch, new Vector2((x0 + x1) * 0.5f, y), props);
                SizeBranch(go, x1 - x0);
                Record(go);
            }

            // 1. Start: wall, flat run, first checkpoint, flowers along the path.
            Block(ground, kit, -14f, -10f, 14f);
            Block(ground, kit, -10f, 14f, 0f);
            var spawn = new GameObject("DefaultSpawn").transform;
            spawn.position = new Vector3(-6f, 0f, 0f);
            CheckpointAt(-2.5f, 0f);
            Flower(4f, 1f); Flower(6f, 1.3f); Flower(8f, 1f);
            Label(labels, "Run  ·  Jump\n(A/D or ←/→, Space)", new Vector2(-4f, 4.2f));

            // 2. Step-ups.
            Block(ground, kit, 14f, 16f, 0.5f);
            Block(ground, kit, 16f, 18f, 1.0f);
            Block(ground, kit, 18f, 20f, 1.5f);
            Label(labels, "Steps", new Vector2(17f, 4.5f));

            // 3. Gaps of 2, 3 and 4 units over a pit.
            Block(ground, kit, 20f, 25f, 0f);
            Block(ground, kit, 27f, 31f, 0f);
            Block(ground, kit, 34f, 38f, 0f);
            Block(ground, kit, 42f, 80f, 0f);
            Flower(26f, 1.6f); Flower(32.5f, 2.2f); Flower(40f, 2.6f);
            Label(labels, "Gaps: 2 · 3 · 4", new Vector2(31f, 5f));
            CheckpointAt(44f, 0f);

            // 4. Variable jump height: pillars of 1, 2 and 2.5 units.
            Block(ground, kit, 48f, 50f, 1f);
            Block(ground, kit, 53f, 55f, 2f);
            Block(ground, kit, 58f, 60f, 2.5f);
            Feather(59f, 4.1f);
            Label(labels, "Tap for small hops\nHold for full height", new Vector2(54f, 6f));

            // 5. One-way branches; drop through with Down + Jump.
            Branch(63f, 66.5f, 2.2f);
            Branch(67.5f, 71f, 4.4f);
            Branch(63f, 66.5f, 6.6f);
            Feather(64.75f, 7.7f);
            Flower(69.25f, 5.4f);
            Label(labels, "Jump up through branches\nDown + Jump to drop", new Vector2(67f, 9.2f));

            // 6. Slopes (26° up, 45° down).
            Terrain("Slope", ground, kit, new Vector2(80f, 0f), new Vector2(86f, 3f), new Vector2(90f, 3f), new Vector2(93f, 0f),
                new Vector2(93f, -7f), new Vector2(80f, -7f));
            Block(ground, kit, 93f, 100f, 0f);
            Flower(88f, 4f);
            Label(labels, "Slopes", new Vector2(86.5f, 6.5f));

            // 7. Vine climb up a tall root wall.
            Block(ground, kit, 100f, 104f, 7f);
            var vine = Place(kit.vine, new Vector2(99.5f, 3.75f), props);
            SizeVine(vine, 7.1f);
            Record(vine);
            Flower(99.5f, 5.5f);
            Label(labels, "Up / Down to climb\nJump to let go", new Vector2(96f, 9f));
            AddZone(zones, "VineZone", new Rect(94f, -1f, 12f, 13f), 7.2f, new Vector2(0f, 1.8f), false);

            // 8. Pool: swim, dive for the feather, jump out.
            Block(ground, kit, 104f, 106f, 0f);
            Block(ground, kit, 106f, 120f, -4.5f, -9f);
            Block(ground, kit, 120f, 124f, 0f);
            Water(props, new Rect(106f, -4.5f, 14f, 4.1f));
            Feather(113f, -3.9f);
            Flower(109f, -1.6f); Flower(117f, -2.2f);
            Label(labels, "Swim  ·  Down to dive\nJump at the surface", new Vector2(113f, 4f));
            CheckpointAt(122f, 0f);

            // 9. Moving logs across a pit, then a lift.
            var log1 = Place(kit.log, new Vector2(126f, 0f), props).GetComponent<MovingPlatform>();
            log1.localWaypoints = new[] { Vector2.zero, new Vector2(8f, 0f) };
            log1.speed = 2.6f;
            log1.waitTime = 0.7f;
            Record(log1.gameObject);
            Block(ground, kit, 136f, 141f, 0f);
            var lift = Place(kit.log, new Vector2(143.5f, 0f), props).GetComponent<MovingPlatform>();
            lift.localWaypoints = new[] { Vector2.zero, new Vector2(0f, 5f) };
            lift.speed = 2f;
            lift.waitTime = 1f;
            Record(lift.gameObject);
            Block(ground, kit, 146f, 186f, 5f);
            Flower(130f, 1.4f); Flower(143.5f, 6f);
            Label(labels, "Ride the logs", new Vector2(131f, 4.5f));

            // 10. Ceiling corner + thorns with a branch bypass.
            Block(ground, kit, 150.5f, 152f, 8.6f, 7.7f);
            Label(labels, "Ceiling corners slip past", new Vector2(151f, 11f), 0.8f);
            var thorns = Place(kit.thorns, new Vector2(157f, 5f), props);
            SizeThorns(thorns, 3.2f);
            Record(thorns);
            Branch(154.5f, 159.5f, 7.1f);
            Label(labels, "Thorns hurt — go over", new Vector2(157f, 10.5f), 0.8f);
            CheckpointAt(162f, 5f);

            // 11. The Mahua tree: end of the gym.
            var tree = new GameObject("MahuaTree").AddComponent<SpriteRenderer>();
            tree.transform.SetParent(props, false);
            tree.transform.position = new Vector3(174f, 5f, 0f);
            tree.sprite = S("Environments/Forest/mahua_tree_hero.png");
            tree.sortingOrder = OrderLandmark;
            Block(ground, kit, 186f, 190f, 20f);
            var goal = new GameObject("GymEnd", typeof(BoxCollider2D));
            goal.transform.SetParent(zones, false);
            goal.transform.position = new Vector3(171f, 6.5f, 0f);
            goal.GetComponent<BoxCollider2D>().size = new Vector2(1f, 3f);
            var story = goal.AddComponent<StoryTrigger>();
            story.caption = "End of the movement gym";
            story.playReaction = true;
            story.reaction = PlayerAnimState.Celebrate;
            AddZone(zones, "TreeZone", new Rect(166f, 3f, 20f, 14f), 7.6f, new Vector2(0f, 2.2f), true, new Vector2(174f, 10.5f));

            // Safety net under everything.
            var kill = new GameObject("KillZone", typeof(BoxCollider2D));
            kill.transform.SetParent(zones, false);
            kill.transform.position = new Vector3(88f, -10f, 0f);
            kill.GetComponent<BoxCollider2D>().size = new Vector2(240f, 2f);
            kill.AddComponent<KillZone>();

            // Player, level context, UI.
            var player = Place(kit.traveller, spawn.position, null).GetComponent<PlayerController>();
            var levelGo = new GameObject("Level");
            var level = levelGo.AddComponent<LevelContext>();
            Set(level, "player", player);
            Set(level, "cameraRig", rig);
            Set(level, "defaultSpawn", spawn);
            Set(rig, "target", player);
            spawn.SetParent(levelGo.transform, true);

            var ui = new GameObject("UI");
            ui.AddComponent<HudController>();
            ui.AddComponent<PauseMenu>();

            SaveScene(scene, GymScenePath);
        }

        static void Water(Transform parent, Rect rect)
        {
            var go = new GameObject("WaterPool", typeof(BoxCollider2D));
            go.transform.SetParent(parent, false);
            go.transform.position = rect.center;
            go.GetComponent<BoxCollider2D>().size = rect.size;
            var water = go.AddComponent<WaterVolume>();

            var body = new GameObject("Body").AddComponent<SpriteRenderer>();
            body.transform.SetParent(go.transform, false);
            body.sprite = S("Tilesets/Forest/water_body.png");
            body.drawMode = SpriteDrawMode.Tiled;
            body.size = new Vector2(rect.width, rect.height - 0.1f);
            body.transform.localPosition = new Vector3(0f, -0.05f, 0f);
            body.sortingOrder = OrderWater;

            var surface = new GameObject("Surface").AddComponent<SpriteRenderer>();
            surface.transform.SetParent(go.transform, false);
            surface.sprite = S("Tilesets/Forest/water_surface.png");
            surface.drawMode = SpriteDrawMode.Tiled;
            surface.size = new Vector2(rect.width, 40f / 128f);
            surface.transform.localPosition = new Vector3(0f, rect.height * 0.5f, 0f);
            surface.sortingOrder = OrderWater + 1;
            water.surfaceVisual = surface;
        }

        static void AddZone(Transform parent, string name, Rect area, float size, Vector2 offset, bool lockToCenter,
            Vector2? framing = null)
        {
            var go = new GameObject(name, typeof(BoxCollider2D));
            go.transform.SetParent(parent, false);
            go.transform.position = area.center;
            go.GetComponent<BoxCollider2D>().size = area.size;
            var zone = go.AddComponent<CameraZone>();
            zone.orthoSize = size;
            zone.offset = offset;
            zone.lockToCenter = lockToCenter;
            if (framing.HasValue)
            {
                var point = new GameObject("FramingPoint").transform;
                point.SetParent(go.transform, false);
                point.position = framing.Value;
                zone.framingPoint = point;
            }
        }

        static void SetBuildScenes()
        {
            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(MenuScenePath, true),
                new EditorBuildSettingsScene(Chapter01ScenePath, true),
                new EditorBuildSettingsScene(GymScenePath, true),
            };
        }
    }
}
