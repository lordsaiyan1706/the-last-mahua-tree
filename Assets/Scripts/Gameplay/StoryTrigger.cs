using MahuaTree.Player;
using MahuaTree.UI;
using UnityEngine;
using UnityEngine.Events;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// One-shot trigger for small story beats: shows a caption, optionally plays a Traveller
    /// reaction (e.g. Celebrate) and fires an event for anything else (camera, wildlife, audio).
    /// Milestone 3 will route the tiger's cinematic through a dedicated sequencer instead.
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class StoryTrigger : MonoBehaviour
    {
        [TextArea] public string caption;
        public float captionSeconds = 3f;
        public bool playReaction;
        public PlayerAnimState reaction = PlayerAnimState.Celebrate;
        public float reactionSeconds = 1.6f;
        public UnityEvent onTriggered;

        bool fired;

        void Awake() => GetComponent<Collider2D>().isTrigger = true;

        void OnTriggerEnter2D(Collider2D other)
        {
            if (fired || !other.TryGetComponent(out PlayerController player)) return;
            fired = true;
            if (!string.IsNullOrEmpty(caption)) HudController.Toast(caption, captionSeconds);
            if (playReaction) player.PlayAction(reaction, reactionSeconds);
            onTriggered?.Invoke();
        }
    }
}
