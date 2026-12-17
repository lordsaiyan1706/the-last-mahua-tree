using MahuaTree.Audio;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Signature mechanic, first form: a faded painted pattern on a stone or trunk. Holding
    /// Interact restores it (the vivid version fades in over the faded one as the hold
    /// progresses); when complete it switches its targets on, e.g. a root bridge grows.
    ///
    /// [REVIEW] The motif drawn on shrines is a placeholder. Final motifs must be approved by
    /// the project lead, ideally drawn by Gond artists (GAME_DESIGN_DOCUMENT §5.4).
    /// Later milestones extend this to tracing / completing missing motifs.
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class PatternShrine : SwitchSource, IInteractable
    {
        [SerializeField] SpriteRenderer faded;
        [SerializeField] SpriteRenderer vivid;
        [SerializeField] ParticleSystem restoreBurst;
        [SerializeField] float holdSeconds = 1.6f;
        [SerializeField] Vector2 promptOffset = new Vector2(0f, 3.2f);

        float shownProgress;
        float targetProgress;
        float glowTime;

        public bool CanInteract => !IsOn;
        public float HoldDuration => holdSeconds;
        public Vector2 PromptPosition => (Vector2)transform.position + promptOffset;

        void Awake()
        {
            GetComponent<Collider2D>().isTrigger = true;
            ApplyVisual(0f);
        }

        public void SetHoldProgress(float progress)
        {
            if (IsOn) return;
            if (targetProgress <= 0f && progress > 0f) AudioManager.Play(Sfx.ShrineHum, transform.position);
            targetProgress = progress;
        }

        public void Interact(PlayerController player)
        {
            if (IsOn) return;
            targetProgress = 1f;
            SetOn(true, false);
            if (restoreBurst != null) restoreBurst.Play();
            AudioManager.Play(Sfx.ShrineRestore, transform.position);
            player.PlayAction(PlayerAnimState.Celebrate, 1.2f);
            glowTime = 0f;
        }

        protected override void OnRestoredFromSave()
        {
            targetProgress = shownProgress = 1f;
            ApplyVisual(1f);
        }

        void Update()
        {
            // Released early: the colour drains back slowly rather than snapping off.
            float rate = targetProgress >= shownProgress ? 10f : 1.5f;
            shownProgress = Mathf.MoveTowards(shownProgress, IsOn ? 1f : targetProgress, rate * Time.deltaTime);
            ApplyVisual(shownProgress);
            if (IsOn && vivid != null)
            {
                // Gentle breathing glow once restored.
                glowTime += Time.deltaTime;
                float pulse = 0.92f + 0.08f * Mathf.Sin(glowTime * 1.7f);
                vivid.color = new Color(pulse, pulse, pulse, 1f);
            }
        }

        void ApplyVisual(float t)
        {
            float eased = t * t * (3f - 2f * t);
            if (vivid != null) vivid.color = new Color(1f, 1f, 1f, eased);
            if (faded != null) faded.color = new Color(1f, 1f, 1f, 1f - eased * 0.85f);
        }

#if UNITY_EDITOR
        public void EditorSetup(SpriteRenderer fadedRenderer, SpriteRenderer vividRenderer, ParticleSystem burst)
        {
            faded = fadedRenderer; vivid = vividRenderer; restoreBurst = burst;
        }
#endif
    }
}
