using System;
using MahuaTree.Audio;
using MahuaTree.Core;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Gentle health model: hazards cost a heart and knock the Traveller back. Losing the last
    /// heart (or falling into a pit) returns to the last checkpoint with hearts restored —
    /// there is no game-over screen (design decision, see GAME_DESIGN_DOCUMENT.md §Failure).
    /// </summary>
    [RequireComponent(typeof(PlayerController))]
    public sealed class PlayerHealth : MonoBehaviour
    {
        [SerializeField] int maxHearts = 5;
        [SerializeField] float invulnerableTime = 1.2f;
        [SerializeField] float knockbackStrength = 7f;
        [SerializeField] SpriteRenderer flashRenderer;

        PlayerController controller;
        float invulnerableTimer;

        public int MaxHearts => maxHearts;
        public int Hearts { get; private set; }
        public event Action<int, int> HeartsChanged;

        void Awake()
        {
            controller = GetComponent<PlayerController>();
            if (flashRenderer == null) flashRenderer = GetComponentInChildren<SpriteRenderer>();
            Hearts = maxHearts;
        }

        void Start() => HeartsChanged?.Invoke(Hearts, maxHearts);

        void Update()
        {
            if (invulnerableTimer <= 0f) return;
            invulnerableTimer -= Time.deltaTime;
            if (flashRenderer != null)
                flashRenderer.enabled = invulnerableTimer <= 0f || Mathf.Repeat(invulnerableTimer, 0.16f) > 0.06f;
        }

        public void TakeHit(Vector2 sourcePosition, int amount = 1)
        {
            if (invulnerableTimer > 0f || GameManager.Instance.IsTransitioning) return;
            Hearts = Mathf.Max(0, Hearts - amount);
            HeartsChanged?.Invoke(Hearts, maxHearts);
            LevelContext.Current?.CameraRig?.AddTrauma(0.35f);
            AudioManager.Play(Sfx.Hurt, transform.position);

            if (Hearts == 0)
            {
                GameManager.Instance.RespawnPlayer(RestoreFull);
                return;
            }

            invulnerableTimer = invulnerableTime;
            Vector2 away = ((Vector2)transform.position - sourcePosition);
            away = new Vector2(Mathf.Sign(away.x == 0f ? (controller.FacingRight ? -1f : 1f) : away.x), 0.8f);
            controller.Knockback(away, knockbackStrength);
            controller.PlayAction(PlayerAnimState.Hurt, 0.35f);
        }

        /// <summary>Pits and other "fall out of the world" volumes: lose a heart, return to checkpoint.</summary>
        public void FellOut()
        {
            if (GameManager.Instance.IsTransitioning) return;
            Hearts = Mathf.Max(0, Hearts - 1);
            HeartsChanged?.Invoke(Hearts, maxHearts);
            GameManager.Instance.RespawnPlayer(() => { if (Hearts == 0) RestoreFull(); });
        }

        public void RestoreFull()
        {
            Hearts = maxHearts;
            invulnerableTimer = 0f;
            if (flashRenderer != null) flashRenderer.enabled = true;
            HeartsChanged?.Invoke(Hearts, maxHearts);
        }
    }
}
