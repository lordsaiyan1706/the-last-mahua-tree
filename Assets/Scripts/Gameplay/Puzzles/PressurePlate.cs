using System.Collections.Generic;
using MahuaTree.Audio;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// A carved stone plate set into the ground. Pressed while the Traveller or a
    /// <see cref="PushableBlock"/> rests on it; released when they leave (momentary), so the
    /// puzzle is "find something to keep it down". Uses a thin trigger above the plate.
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class PressurePlate : SwitchSource
    {
        [SerializeField] SpriteRenderer plate;
        [SerializeField] Sprite upSprite;
        [SerializeField] Sprite downSprite;
        [Tooltip("Seconds the plate stays down after the last weight leaves (prevents flicker).")]
        [SerializeField] float releaseDelay = 0.15f;

        readonly HashSet<Rigidbody2D> weights = new HashSet<Rigidbody2D>();
        float releaseTimer;

        void Awake()
        {
            GetComponent<Collider2D>().isTrigger = true;
            Refresh();
        }

        void FixedUpdate()
        {
            weights.RemoveWhere(b => b == null || !b.gameObject.activeInHierarchy);
            bool pressed = weights.Count > 0;
            if (pressed)
            {
                releaseTimer = releaseDelay;
                if (!IsOn) Press(true);
            }
            else if (IsOn)
            {
                releaseTimer -= Time.fixedDeltaTime;
                if (releaseTimer <= 0f) Press(false);
            }
        }

        void Press(bool down)
        {
            SetOn(down, false);
            AudioManager.Play(down ? Sfx.PlateDown : Sfx.PlateUp, transform.position);
            Refresh();
        }

        void Refresh()
        {
            if (plate != null && upSprite != null && downSprite != null) plate.sprite = IsOn ? downSprite : upSprite;
        }

        static bool CountsAsWeight(Rigidbody2D body) =>
            body != null && (body.GetComponent<PlayerController>() != null || body.GetComponent<PushableBlock>() != null);

        void OnTriggerEnter2D(Collider2D other)
        {
            if (CountsAsWeight(other.attachedRigidbody)) weights.Add(other.attachedRigidbody);
        }

        void OnTriggerExit2D(Collider2D other)
        {
            if (other.attachedRigidbody != null) weights.Remove(other.attachedRigidbody);
        }

#if UNITY_EDITOR
        public void EditorSetup(SpriteRenderer renderer, Sprite up, Sprite down)
        {
            plate = renderer; upSprite = up; downSprite = down;
        }
#endif
    }
}
