using MahuaTree.Audio;
using MahuaTree.Core;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Saves progress when the Traveller passes. Visual: a carved stone marker whose pattern
    /// lights up when active. Ids must be unique per scene (the builder assigns them).
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class Checkpoint : MonoBehaviour
    {
        [SerializeField] string id;
        [SerializeField] Transform spawnPoint;
        [SerializeField] SpriteRenderer marker;
        [SerializeField] Sprite inactiveSprite;
        [SerializeField] Sprite activeSprite;
        [SerializeField] ParticleSystem activateBurst;

        public string Id => id;
        public Vector2 SpawnPosition => spawnPoint != null ? (Vector2)spawnPoint.position : (Vector2)transform.position;

        void Awake()
        {
            GetComponent<Collider2D>().isTrigger = true;
            SetActiveVisual(false);
        }

        public void SetActiveVisual(bool active)
        {
            if (marker != null && activeSprite != null && inactiveSprite != null)
                marker.sprite = active ? activeSprite : inactiveSprite;
        }

        void OnTriggerEnter2D(Collider2D other)
        {
            if (other.GetComponent<PlayerController>() == null) return;
            var gm = GameManager.Instance;
            if (gm.Progress.checkpointId == id) return;
            gm.ReachCheckpoint(this);
            if (activateBurst != null) activateBurst.Play();
            AudioManager.Play(Sfx.Checkpoint, transform.position);
            if (other.TryGetComponent(out PlayerHealth health)) health.RestoreFull();
            MahuaTree.UI.HudController.Toast("Progress saved");
        }

#if UNITY_EDITOR
        public void EditorSetup(string newId, Transform spawn, SpriteRenderer renderer, Sprite inactive, Sprite active)
        {
            id = newId; spawnPoint = spawn; marker = renderer; inactiveSprite = inactive; activeSprite = active;
        }
#endif
    }
}
