using System.Collections.Generic;
using MahuaTree.CameraSystem;
using MahuaTree.Gameplay;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Core
{
    /// <summary>
    /// One per gameplay scene. Knows the player, camera, default spawn and all checkpoints,
    /// and places the player at the saved checkpoint when the scene starts.
    /// </summary>
    [DefaultExecutionOrder(-200)]
    public sealed class LevelContext : MonoBehaviour
    {
        [SerializeField] int chapter = 1;
        [SerializeField] string displayName = "Movement Gym";
        [SerializeField] PlayerController player;
        [SerializeField] CameraRig2D cameraRig;
        [SerializeField] Transform defaultSpawn;

        readonly Dictionary<string, Checkpoint> checkpoints = new Dictionary<string, Checkpoint>();
        readonly List<string> flowerIds = new List<string>();
        readonly List<string> featherIds = new List<string>();

        public static LevelContext Current { get; private set; }
        public int Chapter => chapter;
        public string DisplayName => displayName;
        public PlayerController Player => player;
        public CameraRig2D CameraRig => cameraRig;
        public int FlowerTotal => flowerIds.Count;
        public int FeatherTotal => featherIds.Count;
        public int FlowersFound => CountCollected(flowerIds);
        public int FeathersFound => CountCollected(featherIds);

        void Awake()
        {
            Current = this;
            if (player == null) player = FindFirstObjectByType<PlayerController>();
            if (cameraRig == null) cameraRig = FindFirstObjectByType<CameraRig2D>();
            foreach (var cp in FindObjectsByType<Checkpoint>(FindObjectsSortMode.None))
            {
                if (string.IsNullOrEmpty(cp.Id)) continue;
                if (checkpoints.ContainsKey(cp.Id)) Debug.LogWarning($"Duplicate checkpoint id '{cp.Id}'", cp);
                else checkpoints.Add(cp.Id, cp);
            }
            // Count this scene's collectibles before any hide themselves (Collectible.Start).
            foreach (var c in FindObjectsByType<Collectible>(FindObjectsSortMode.None))
            {
                if (string.IsNullOrEmpty(c.Id)) continue;
                (c.Kind == CollectibleKind.MahuaFlower ? flowerIds : featherIds).Add(c.Id);
            }
        }

        static int CountCollected(List<string> ids)
        {
            var progress = GameManager.Instance != null ? GameManager.Instance.Progress : null;
            if (progress == null) return 0;
            int n = 0;
            foreach (var id in ids)
                if (progress.HasCollected(id)) n++;
            return n;
        }

        void OnDestroy()
        {
            if (Current == this) Current = null;
        }

        void Start()
        {
            var gm = GameManager.Instance;
            gm.EnterLevel(this);
            string id = gm.Progress.checkpointId;
            if (!string.IsNullOrEmpty(id) && checkpoints.TryGetValue(id, out var cp))
            {
                cp.SetActiveVisual(true);
                player.Teleport(cp.SpawnPosition);
            }
            else if (defaultSpawn != null)
            {
                player.Teleport(defaultSpawn.position);
            }
        }

        public Vector2 RespawnPosition()
        {
            string id = GameManager.Instance.Progress.checkpointId;
            if (!string.IsNullOrEmpty(id) && checkpoints.TryGetValue(id, out var cp)) return cp.SpawnPosition;
            return defaultSpawn != null ? (Vector2)defaultSpawn.position : (Vector2)player.transform.position;
        }

        public void OnCheckpointActivated(Checkpoint active)
        {
            foreach (var cp in checkpoints.Values) cp.SetActiveVisual(cp == active);
        }
    }
}
