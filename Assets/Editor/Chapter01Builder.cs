using System.Collections.Generic;
using MahuaTree.Audio;
using MahuaTree.CameraSystem;
using MahuaTree.Core;
using MahuaTree.Environment;
using MahuaTree.Gameplay;
using MahuaTree.Player;
using MahuaTree.UI;
using MahuaTree.Wildlife;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace MahuaTree.EditorTools
{
    /// <summary>
    /// Chapter 1, "The Fading Bloom": puzzle and wildlife prefabs, the sound library, and the
    /// Chapter01 scene. Layout and beats are documented in GAME_DESIGN_DOCUMENT.md §11.
    /// All coordinates are world units; ground level is y = 0 unless noted.
    /// </summary>
    public static partial class Milestone1Builder
    {
        const string Chapter01ScenePath = "Assets/Scenes/Chapter01/Chapter01.unity";
        const string SoundLibraryPath = "Assets/Resources/SoundLibrary.asset";
        const string AudioRoot = "Assets/Audio";
        const string ForestAmbiencePath = AudioRoot + "/Ambient/amb_forest_loop.wav";
        const string StreamLoopPath = AudioRoot + "/Ambient/amb_stream_loop.wav";
        const int OrderBackgroundProps = -65;
        const int OrderHiddenBehindTerrain = -5;

        sealed partial class Kit
        {
            public GameObject lever, plate, gate, block, shrine, deer, flock;
        }

        // ------------------------------------------------------------------ Sound library

        static AudioClip Clip(string relative)
        {
            var clip = AssetDatabase.LoadAssetAtPath<AudioClip>($"{AudioRoot}/{relative}");
            if (clip == null) Debug.LogWarning($"Mahua Tree: missing audio {AudioRoot}/{relative} (run Tools/AudioGen/generate_audio.py).");
            return clip;
        }

        /// <summary>Creates Resources/SoundLibrary. Only cues with no clips are filled, so hand edits survive re-runs.</summary>
        static void EnsureSoundLibrary()
        {
            var lib = AssetDatabase.LoadAssetAtPath<SoundLibrary>(SoundLibraryPath);
            bool created = lib == null;
            if (created) lib = ScriptableObject.CreateInstance<SoundLibrary>();

            void Cue(Sfx cue, float volume, float jitter, float minInterval, params string[] files)
            {
                var entry = lib.Find(cue);
                if (entry == null)
                {
                    entry = new SfxEntry { cue = cue, volume = volume, pitchJitter = jitter, minInterval = minInterval };
                    lib.entries.Add(entry);
                }
                if (entry.clips != null && entry.clips.Length > 0) return;
                var clips = new List<AudioClip>();
                foreach (var f in files)
                {
                    var c = Clip("SFX/" + f);
                    if (c != null) clips.Add(c);
                }
                entry.clips = clips.ToArray();
            }

            Cue(Sfx.Footstep, 0.45f, 0.12f, 0.05f, "footstep_soil_00.wav", "footstep_soil_01.wav", "footstep_soil_02.wav", "footstep_soil_03.wav");
            Cue(Sfx.Jump, 0.35f, 0.08f, 0.05f, "jump.wav");
            Cue(Sfx.Land, 0.6f, 0.08f, 0.05f, "land.wav");
            Cue(Sfx.Splash, 0.7f, 0.1f, 0.1f, "splash.wav");
            Cue(Sfx.CollectFlower, 0.6f, 0.02f, 0.04f, "collect_flower.wav");
            Cue(Sfx.CollectFeather, 0.7f, 0.02f, 0.04f, "collect_feather.wav");
            Cue(Sfx.Checkpoint, 0.6f, 0f, 0.5f, "checkpoint.wav");
            Cue(Sfx.Lever, 0.8f, 0.04f, 0.2f, "lever.wav");
            Cue(Sfx.PlateDown, 0.7f, 0.05f, 0.15f, "plate_down.wav");
            Cue(Sfx.PlateUp, 0.5f, 0.05f, 0.15f, "plate_up.wav");
            Cue(Sfx.GateMove, 0.6f, 0.05f, 0.3f, "gate_move.wav");
            Cue(Sfx.BlockScrape, 0.45f, 0.12f, 0.2f, "block_scrape.wav");
            Cue(Sfx.ShrineHum, 0.5f, 0f, 0.5f, "shrine_hum.wav");
            Cue(Sfx.ShrineRestore, 0.75f, 0f, 1f, "shrine_restore.wav");
            Cue(Sfx.BridgeGrow, 0.7f, 0f, 1f, "bridge_grow.wav");
            Cue(Sfx.Hurt, 0.6f, 0.06f, 0.2f, "hurt.wav");
            Cue(Sfx.UiClick, 0.5f, 0.04f, 0.03f, "ui_click.wav");
            Cue(Sfx.BirdsScatter, 0.6f, 0.08f, 0.5f, "birds_scatter.wav");
            Cue(Sfx.DeerFlee, 0.6f, 0.05f, 0.5f, "deer_flee.wav");
            Cue(Sfx.ChapterComplete, 0.7f, 0f, 1f, "chapter_complete.wav");

            if (created) AssetDatabase.CreateAsset(lib, SoundLibraryPath);
            else EditorUtility.SetDirty(lib);
        }

        // ------------------------------------------------------------------ Prefabs

        static void BuildChapterPrefabs(Kit kit)
        {
            kit.lever = SavePrefab(BuildLever(), "Assets/Prefabs/Puzzles/Lever.prefab");
            kit.plate = SavePrefab(BuildPlate(), "Assets/Prefabs/Puzzles/PressurePlate.prefab");
            kit.gate = SavePrefab(BuildGate(), "Assets/Prefabs/Puzzles/BambooGate.prefab");
            kit.block = SavePrefab(BuildBlock(), "Assets/Prefabs/Puzzles/PushableBlock.prefab");
            kit.shrine = SavePrefab(BuildShrine(kit), "Assets/Prefabs/Puzzles/PatternShrine.prefab");
            kit.deer = SavePrefab(BuildDeer(), "Assets/Prefabs/Wildlife/Deer.prefab");
            kit.flock = SavePrefab(BuildFlock(), "Assets/Prefabs/Wildlife/BirdFlock.prefab");
        }

        static GameObject BuildLever()
        {
            var root = new GameObject("Lever");
            var box = root.AddComponent<BoxCollider2D>();
            box.isTrigger = true;
            box.size = new Vector2(2.2f, 2.4f);
            box.offset = new Vector2(0f, 1.2f);
            var handle = new GameObject("Handle").AddComponent<SpriteRenderer>();
            handle.transform.SetParent(root.transform, false);
            handle.sprite = S("Props/Puzzles/lever_off.png");
            handle.sortingOrder = OrderProps;
            root.AddComponent<Lever>().EditorSetup(handle, S("Props/Puzzles/lever_off.png"), S("Props/Puzzles/lever_on.png"));
            return root;
        }

        static GameObject BuildPlate()
        {
            var root = new GameObject("PressurePlate");
            var box = root.AddComponent<BoxCollider2D>();
            box.isTrigger = true;
            box.size = new Vector2(1.5f, 0.35f);
            box.offset = new Vector2(0f, 0.2f);
            var plate = new GameObject("Plate").AddComponent<SpriteRenderer>();
            plate.transform.SetParent(root.transform, false);
            plate.sprite = S("Props/Puzzles/pressure_plate_up.png");
            plate.sortingOrder = OrderProps;
            var pp = root.AddComponent<PressurePlate>();
            pp.EditorSetup(plate, S("Props/Puzzles/pressure_plate_up.png"), S("Props/Puzzles/pressure_plate_down.png"));
            return root;
        }

        static GameObject BuildGate()
        {
            var root = new GameObject("BambooGate");
            var rb = root.AddComponent<Rigidbody2D>();
            rb.bodyType = RigidbodyType2D.Kinematic;
            rb.interpolation = RigidbodyInterpolation2D.Interpolate;
            var box = root.AddComponent<BoxCollider2D>();
            box.size = new Vector2(0.75f, 3.4f);
            var sr = root.AddComponent<SpriteRenderer>();
            sr.sprite = S("Props/Puzzles/bamboo_gate.png");
            // Drawn behind the terrain so the gate disappears into the rock as it slides open.
            sr.sortingOrder = OrderHiddenBehindTerrain;
            root.AddComponent<Gate>();
            return root;
        }

        static GameObject BuildBlock()
        {
            var root = new GameObject("PushableBlock");
            var rb = root.AddComponent<Rigidbody2D>();
            rb.mass = 20f;
            rb.gravityScale = 3f;
            rb.freezeRotation = true;
            var box = root.AddComponent<BoxCollider2D>();
            box.size = new Vector2(1.2f, 1.2f);
            var sr = root.AddComponent<SpriteRenderer>();
            sr.sprite = S("Props/Puzzles/pushable_block.png");
            sr.sortingOrder = OrderPlatforms;
            root.AddComponent<PushableBlock>();
            return root;
        }

        static GameObject BuildShrine(Kit kit)
        {
            var root = new GameObject("PatternShrine");
            var box = root.AddComponent<BoxCollider2D>();
            box.isTrigger = true;
            box.size = new Vector2(3.2f, 3f);
            box.offset = new Vector2(0f, 1.5f);
            var faded = new GameObject("Faded").AddComponent<SpriteRenderer>();
            faded.transform.SetParent(root.transform, false);
            faded.sprite = S("Props/Puzzles/pattern_shrine_faded.png");
            faded.sortingOrder = OrderProps - 1;
            var vivid = new GameObject("Vivid").AddComponent<SpriteRenderer>();
            vivid.transform.SetParent(root.transform, false);
            vivid.sprite = S("Props/Puzzles/pattern_shrine_vivid.png");
            vivid.sortingOrder = OrderProps;
            vivid.color = new Color(1f, 1f, 1f, 0f);

            var burst = CreateParticles("RestoreBurst", root.transform, kit.particles, Mustard, burstOnly: true);
            burst.transform.localPosition = new Vector3(0f, 1.5f, 0f);
            var main = burst.main;
            main.startLifetime = new ParticleSystem.MinMaxCurve(0.8f, 1.6f);
            main.startSpeed = new ParticleSystem.MinMaxCurve(0.6f, 3f);
            main.startSize = new ParticleSystem.MinMaxCurve(0.1f, 0.3f);
            main.gravityModifier = -0.15f;
            main.playOnAwake = false;
            var em = burst.emission;
            em.enabled = true;
            em.rateOverTime = 0f;
            em.SetBursts(new[] { new ParticleSystem.Burst(0f, 48) });
            var shape = burst.shape;
            shape.shapeType = ParticleSystemShapeType.Circle;
            shape.radius = 0.9f;

            root.AddComponent<PatternShrine>().EditorSetup(faded, vivid, burst);
            return root;
        }

        static Sprite[] Frames(string prefix, int count)
        {
            var frames = new Sprite[count];
            for (int i = 0; i < count; i++) frames[i] = S($"{prefix}_{i:00}.png");
            return frames;
        }

        static GameObject BuildDeer()
        {
            var root = new GameObject("Deer");
            var body = new GameObject("Body").AddComponent<SpriteRenderer>();
            body.transform.SetParent(root.transform, false);
            body.sprite = S("Characters/Wildlife/Deer/deer_graze_00.png");
            // On a plane just behind the path: the grass edge of the terrain hides its hooves.
            body.sortingOrder = OrderBackgroundProps;
            root.transform.localScale = Vector3.one * 0.8f;
            root.AddComponent<FleeingAnimal>().EditorSetup(body,
                Frames("Characters/Wildlife/Deer/deer_graze", 2), S("Characters/Wildlife/Deer/deer_alert.png"),
                Frames("Characters/Wildlife/Deer/deer_run", 4));
            return root;
        }

        static GameObject BuildFlock()
        {
            var root = new GameObject("BirdFlock");
            float[] xs = { -0.9f, -0.2f, 0.55f, 1.1f };
            for (int i = 0; i < xs.Length; i++)
            {
                var b = new GameObject($"Bird{i}").AddComponent<SpriteRenderer>();
                b.transform.SetParent(root.transform, false);
                b.transform.localPosition = new Vector3(xs[i], 0.18f, 0f);
                b.sprite = S("Characters/Wildlife/Bird/bird_perch.png");
                b.sortingOrder = OrderProps + 1;
                b.flipX = i % 2 == 1;
            }
            root.AddComponent<BirdFlock>().EditorSetup(
                new[] { S("Characters/Wildlife/Bird/bird_perch.png"), S("Characters/Wildlife/Bird/bird_peck.png") },
                new[] { S("Characters/Wildlife/Bird/bird_up.png"), S("Characters/Wildlife/Bird/bird_mid.png"), S("Characters/Wildlife/Bird/bird_down.png") });
            return root;
        }

        // ------------------------------------------------------------------ Scene helpers

        /// <summary>Places collectibles/checkpoints with stable, unique ids for one scene.</summary>
        sealed class Placer
        {
            readonly string scene;
            readonly Kit kit;
            readonly Transform pickups, props;
            int flowers, feathers, checkpoints;

            public Placer(string scene, Kit kit, Transform pickups, Transform props)
            {
                this.scene = scene; this.kit = kit; this.pickups = pickups; this.props = props;
            }

            public void Flower(float x, float y)
            {
                var go = Place(kit.flower, new Vector2(x, y), pickups);
                go.GetComponent<Collectible>().EditorSetup($"{scene}.flower.{flowers++:00}", CollectibleKind.MahuaFlower, go.transform.Find("Visual"));
                Record(go);
            }

            public void Feather(float x, float y)
            {
                var go = Place(kit.feather, new Vector2(x, y), pickups);
                go.GetComponent<Collectible>().EditorSetup($"{scene}.feather.{feathers++:00}", CollectibleKind.Feather, go.transform.Find("Visual"));
                Record(go);
            }

            public void Checkpoint(float x, float y)
            {
                var go = Place(kit.checkpoint, new Vector2(x, y), props);
                var marker = go.transform.Find("Marker").GetComponent<SpriteRenderer>();
                go.GetComponent<Checkpoint>().EditorSetup($"{scene}.cp.{checkpoints++:00}", go.transform.Find("Spawn"), marker,
                    S("Props/Forest/checkpoint_stone_inactive.png"), S("Props/Forest/checkpoint_stone_active.png"));
                Record(go);
            }

            public void Branch(float x0, float x1, float y)
            {
                var go = Place(kit.branch, new Vector2((x0 + x1) * 0.5f, y), props);
                SizeBranch(go, x1 - x0);
                Record(go);
            }
        }

        /// <summary>A single background sprite with parallax, authored to sit at its position when the camera is over it.</summary>
        static SpriteRenderer BackgroundProp(Transform parent, string name, Sprite sprite, Vector2 position, float scale,
            Vector2 factor, int order, float cameraY, Color tint)
        {
            var go = new GameObject(name);
            go.transform.SetParent(parent, false);
            go.transform.position = position;
            go.transform.localScale = Vector3.one * scale;
            var sr = go.AddComponent<SpriteRenderer>();
            sr.sprite = sprite;
            sr.sortingOrder = order;
            sr.color = tint;
            var layer = go.AddComponent<ParallaxLayer>();
            layer.factor = factor;
            layer.SetReference(new Vector2(position.x, cameraY));
            return sr;
        }

        static StoryTrigger Caption(Transform parent, string text, float x, float y, float seconds = 3.5f)
        {
            var go = new GameObject("Caption_" + x.ToString("0"), typeof(BoxCollider2D));
            go.transform.SetParent(parent, false);
            go.transform.position = new Vector3(x, y + 2f, 0f);
            go.GetComponent<BoxCollider2D>().size = new Vector2(1f, 5f);
            var story = go.AddComponent<StoryTrigger>();
            story.caption = text;
            story.captionSeconds = seconds;
            return story;
        }

        /// <summary>A low curb: gentle ramp on the left, vertical face on the right (x1). Stops pushed blocks, not walkers.</summary>
        static void Curb(Transform parent, Kit kit, float rampStart, float x1, float height)
        {
            Terrain($"Curb_{x1:0}", parent, kit, new Vector2(rampStart, 0f), new Vector2(x1 - 0.4f, height), new Vector2(x1, height),
                new Vector2(x1, -1f), new Vector2(rampStart, -1f));
        }

        /// <summary>Mirror of <see cref="Curb"/>: vertical face on the left (x0), gentle ramp down to the right.</summary>
        static void Lip(Transform parent, Kit kit, float x0, float rampEnd, float height)
        {
            Terrain($"Lip_{x0:0}", parent, kit, new Vector2(x0, -1f), new Vector2(x0, height), new Vector2(x0 + 0.4f, height),
                new Vector2(rampEnd, 0f), new Vector2(rampEnd, -1f));
        }

        // ------------------------------------------------------------------ Chapter 1

        static void BuildChapter01Scene(Kit kit)
        {
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            const string sceneName = SceneNames.Chapter01;
            const float camY = 1.4f;

            var cam = CreateCamera(new Vector3(-8f, camY, -10f), 6f);
            var rig = cam.gameObject.AddComponent<CameraRig2D>();
            var rigSo = new SerializedObject(rig);
            rigSo.FindProperty("worldBounds").rectValue = new Rect(-16f, -8.5f, 270f, 30f);
            rigSo.ApplyModifiedPropertiesWithoutUndo();
            Motes(cam.transform, kit);

            var backdrop = Group("Backdrop");
            Vector2 camRef = cam.transform.position;
            ForestBackdrop(backdrop, 117f, 320f, -1f, camRef);
            var fg = Layer("ForegroundFoliage", backdrop, S("Backgrounds/Forest/fg_foliage.png"), new Vector2(-0.15f, 1f), OrderForeground,
                new Vector2(117f, camY - 7.6f), 0.6f, 360f, camRef);
            fg.color = new Color(1f, 1f, 1f, 0.95f);

            var ground = Group("Terrain");
            var props = Group("Props");
            var puzzles = Group("Puzzles");
            var wildlife = Group("Wildlife");
            var pickups = Group("Collectibles");
            var story = Group("Story");
            var zones = Group("Zones");
            var audio = Group("Audio");
            var p = new Placer(sceneName, kit, pickups, props);

            // ---- S1 Settlement edge (x -16..32): huts behind, a grazing deer, a harmless ditch, then the first pit.
            Block(ground, kit, -16f, -12f, 14f);
            Block(ground, kit, -12f, 8f, 0f);
            var spawn = new GameObject("DefaultSpawn").transform;
            spawn.position = new Vector3(-8f, 0f, 0f);
            var hutTint = new Color(0.86f, 0.86f, 0.86f, 1f);
            BackgroundProp(backdrop, "Hut_A", S("Environments/Forest/hut_a.png"), new Vector2(-10.5f, 0.25f), 0.75f,
                new Vector2(0.18f, 0.1f), OrderLandmark, camY, hutTint);
            BackgroundProp(backdrop, "Hut_B", S("Environments/Forest/hut_b.png"), new Vector2(-3.5f, 0.25f), 0.7f,
                new Vector2(0.18f, 0.1f), OrderLandmark, camY, hutTint);
            Caption(story, "The Mahua should be in bloom by now.", -4f, 0f);
            p.Flower(-1f, 1.1f); p.Flower(2f, 1.3f); p.Flower(5f, 1.1f);
            Block(ground, kit, 8f, 10f, -1f);          // ditch: teaches jumping with no penalty
            Block(ground, kit, 10f, 26f, 0f);
            Place(kit.deer, new Vector2(18f, 0.2f), wildlife).name = "Deer_Settlement";
            p.Checkpoint(13f, 0f);
            Block(ground, kit, 21f, 23f, 1f);          // tap-jump step
            p.Flower(22f, 2.2f);
            p.Flower(27.5f, 2.3f);                     // over the first real pit (26..29)
            Block(ground, kit, 29f, 34f, 0f);

            // ---- S2 Stream pool (x 34..52): swim and dive for a feather, or stay dry on the branches.
            Block(ground, kit, 34f, 46f, -4f, -9f);
            Water(props, new Rect(34f, -4f, 12f, 3.6f));
            Block(ground, kit, 46f, 52f, 0f);
            p.Branch(35f, 38.5f, 2.0f);
            p.Branch(39.5f, 43f, 2.6f);
            p.Branch(43.5f, 46f, 2.0f);
            p.Flower(36.75f, 3.0f); p.Flower(41.25f, 3.6f); p.Flower(44.75f, 3.0f);
            p.Feather(40f, -3.3f);
            Place(kit.flock, new Vector2(41.25f, 2.6f), wildlife).name = "Birds_Stream";
            var stream = new GameObject("StreamSound", typeof(AudioSource));
            stream.transform.SetParent(audio, false);
            stream.transform.position = new Vector3(40f, -1f, 0f);
            var streamSource = stream.GetComponent<AudioSource>();
            streamSource.clip = AssetDatabase.LoadAssetAtPath<AudioClip>(StreamLoopPath);
            streamSource.playOnAwake = false;
            streamSource.loop = true;
            stream.AddComponent<AmbientEmitter>().volume = 0.45f;

            // ---- S3 Lever and bamboo gate (x 52..92): climb the vine to the lever, return through the tunnel.
            Block(ground, kit, 52f, 106f, 0f);
            p.Checkpoint(55f, 0f);
            // Root mass + cliff: its underside (y 3.4) is the tunnel ceiling from x 64 to 86.
            Terrain("RootMass", ground, kit, new Vector2(64f, 3.4f), new Vector2(64f, 7.2f), new Vector2(80f, 7.2f),
                new Vector2(80f, 14f), new Vector2(86f, 14f), new Vector2(86f, 3.4f));
            var vine = Place(kit.vine, new Vector2(63.5f, 3.75f), props);
            SizeVine(vine, 7.1f);
            Record(vine);
            var lever1 = Place(kit.lever, new Vector2(76f, 7.2f), puzzles).GetComponent<Lever>();
            var gate1 = Place(kit.gate, new Vector2(72f, 1.7f), puzzles).GetComponent<Gate>();
            lever1.EditorSetupSwitch($"{sceneName}.lever.tunnel", true, gate1);
            Record(lever1.gameObject);
            p.Flower(63.5f, 5.6f); p.Flower(69f, 8.2f); p.Flower(78.5f, 8.4f);
            AddZone(zones, "TunnelZone", new Rect(58f, -1f, 30f, 17f), 7.2f, new Vector2(0f, 1.4f), true, new Vector2(72f, 4.4f));

            // ---- S4 Pushable block (x 86..112): push the block to the ledge and climb.
            Curb(ground, kit, 90f, 93.4f, 0.5f);
            var block1 = Place(kit.block, new Vector2(98f, 0.6f), puzzles);
            block1.name = "Block_Ledge";
            Block(ground, kit, 106f, 124f, 3.4f);
            p.Flower(100f, 1.2f); p.Flower(105.3f, 2.8f); p.Flower(109f, 4.4f);
            p.Branch(110f, 113f, 5.6f);
            p.Feather(111.5f, 6.6f);

            // ---- S5 Pattern shrine and root bridge (x 112..150): restore the pattern; roots bridge the pit.
            p.Checkpoint(114f, 3.4f);
            var shrine = Place(kit.shrine, new Vector2(120f, 3.4f), puzzles).GetComponent<PatternShrine>();
            var bridgeGo = new GameObject("RootBridge");
            bridgeGo.transform.SetParent(puzzles, false);
            bridgeGo.transform.position = new Vector3(124f, 3.4f, 0f);
            for (int i = 0; i < 14; i++)
            {
                var seg = new GameObject($"Segment{i:00}");
                seg.transform.SetParent(bridgeGo.transform, false);
                seg.transform.localPosition = new Vector3(i + 0.5f, 0f, 0f);
                var sr = seg.AddComponent<SpriteRenderer>();
                sr.sprite = S($"Props/Puzzles/root_bridge_{i % 3}.png");
                sr.sortingOrder = OrderPlatforms;
                var col = seg.AddComponent<BoxCollider2D>();
                col.size = new Vector2(1.02f, 0.3f);
                col.offset = new Vector2(0f, -0.15f);
            }
            var bridge = bridgeGo.AddComponent<GrowingBridge>();
            shrine.EditorSetupSwitch($"{sceneName}.shrine.rootbridge", true, bridge);
            Record(shrine.gameObject);
            Block(ground, kit, 138f, 146f, 3.4f);
            p.Flower(128f, 4.5f); p.Flower(131f, 4.8f); p.Flower(134f, 4.5f);  // floating over the pit: a hint
            AddZone(zones, "BridgeZone", new Rect(116f, -1f, 26f, 14f), 7f, new Vector2(0f, 1.4f), true, new Vector2(130f, 5f));

            // ---- S6 Pressure plate and second gate (x 146..186).
            Terrain("SlopeDown", ground, kit, new Vector2(146f, 3.4f), new Vector2(152f, 0f), new Vector2(152f, -7f), new Vector2(146f, -7f));
            Block(ground, kit, 152f, 188f, 0f);
            p.Checkpoint(152.5f, 0f);
            Curb(ground, kit, 153.6f, 155.4f, 0.5f);
            var block2 = Place(kit.block, new Vector2(157.5f, 0.6f), puzzles);
            block2.name = "Block_Plate";
            var plate = Place(kit.plate, new Vector2(163f, 0f), puzzles).GetComponent<PressurePlate>();
            Lip(ground, kit, 164.2f, 166.2f, 0.5f);   // stops the block on the plate; the Traveller hops over
            var gate2Go = Place(kit.gate, new Vector2(170.8f, 1.7f), puzzles);
            var gate2 = gate2Go.GetComponent<Gate>();
            gate2.closeSpeed = 9f;                    // shuts before anyone can sprint from the plate
            Record(gate2Go);
            plate.EditorSetupSwitch($"{sceneName}.plate.gate2", false, gate2);
            Record(plate.gameObject);
            Terrain("Overhang", ground, kit, new Vector2(170f, 3.4f), new Vector2(170f, 14f), new Vector2(178f, 14f), new Vector2(178f, 3.4f));
            p.Flower(160f, 2.4f); p.Flower(167.5f, 1.2f); p.Flower(174f, 1.2f);
            AddZone(zones, "PlateZone", new Rect(152f, -1f, 26f, 14f), 7f, new Vector2(0f, 1.4f), true, new Vector2(165f, 3f));
            Place(kit.deer, new Vector2(184f, 0.2f), wildlife).name = "Deer_Tunnel";

            // ---- S7 Ravine (x 188..202): ride the log. A presence beat is reserved here, pending review.
            p.Checkpoint(185f, 0f);
            var log = Place(kit.log, new Vector2(189.5f, 0f), props).GetComponent<MovingPlatform>();
            log.localWaypoints = new[] { Vector2.zero, new Vector2(10.9f, 0f) };
            log.speed = 2.4f;
            log.waitTime = 0.9f;
            Record(log.gameObject);
            Block(ground, kit, 202f, 254f, 0f);
            p.Branch(194f, 197f, 2.4f);
            p.Feather(195.5f, 3.4f);
            p.Flower(192f, 1.6f); p.Flower(199f, 1.6f); p.Flower(204f, 1.1f);
            var presence = new GameObject("PresenceBeat_REVIEW");
            presence.transform.SetParent(story, false);
            presence.transform.position = new Vector3(195f, 6f, 0f);
            presence.AddComponent<DesignNote>().note =
                "[REVIEW] Chapter 1 beat: 'Something watches from the trees' (GDD §4).\n" +
                "Intentionally empty. Waiting for the project lead's design rules for Baghdev.\n" +
                "Do not add tiger art, silhouettes, eyes, sounds or behaviour here without approval.";
            presence.SetActive(false);

            // ---- S8 The silent Mahua (x 216..254).
            Block(ground, kit, 254f, 258f, 14f);
            var tree = new GameObject("MahuaTree_Bare").AddComponent<SpriteRenderer>();
            tree.transform.SetParent(props, false);
            tree.transform.position = new Vector3(238f, 0f, 0f);
            tree.sprite = S("Environments/Forest/mahua_tree_bare.png");
            tree.sortingOrder = OrderLandmark;
            Caption(story, "Not a single flower. Not even a bud.", 224f, 0f, 4f);
            var exitGo = new GameObject("ChapterExit", typeof(BoxCollider2D));
            exitGo.transform.SetParent(story, false);
            exitGo.transform.position = new Vector3(233f, 2f, 0f);
            exitGo.GetComponent<BoxCollider2D>().size = new Vector2(1f, 5f);
            exitGo.AddComponent<ChapterExit>().EditorSetup(1, "The Fading Bloom",
                "The great Mahua has not bloomed.", tree.transform);
            AddZone(zones, "ClearingZone", new Rect(216f, -1f, 38f, 16f), 7.8f, new Vector2(0f, 1.4f), true, new Vector2(237f, 5f));

            // Safety net under everything.
            var kill = new GameObject("KillZone", typeof(BoxCollider2D));
            kill.transform.SetParent(zones, false);
            kill.transform.position = new Vector3(120f, -10f, 0f);
            kill.GetComponent<BoxCollider2D>().size = new Vector2(290f, 2f);
            kill.AddComponent<KillZone>();

            var ambience = new GameObject("Ambience").AddComponent<AmbiencePlayer>();
            ambience.transform.SetParent(audio, false);
            ambience.ambience = AssetDatabase.LoadAssetAtPath<AudioClip>(ForestAmbiencePath);

            // Player, level context, UI.
            var player = Place(kit.traveller, spawn.position, null).GetComponent<PlayerController>();
            var levelGo = new GameObject("Level");
            var level = levelGo.AddComponent<LevelContext>();
            var levelSo = new SerializedObject(level);
            levelSo.FindProperty("chapter").intValue = 1;
            levelSo.FindProperty("displayName").stringValue = "The Fading Bloom";
            levelSo.ApplyModifiedPropertiesWithoutUndo();
            Set(level, "player", player);
            Set(level, "cameraRig", rig);
            Set(level, "defaultSpawn", spawn);
            Set(rig, "target", player);
            spawn.SetParent(levelGo.transform, true);

            var ui = new GameObject("UI");
            ui.AddComponent<HudController>();
            ui.AddComponent<PauseMenu>();

            SaveScene(scene, Chapter01ScenePath);
        }
    }
}
