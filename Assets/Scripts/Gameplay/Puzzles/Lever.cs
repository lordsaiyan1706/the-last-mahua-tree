using MahuaTree.Audio;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// A wooden lever. One pull switches its targets on and it stays on (Chapter 1 levers are
    /// one-way, so a puzzle can never be undone into an unsolvable state).
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class Lever : SwitchSource, IInteractable
    {
        [SerializeField] SpriteRenderer handle;
        [SerializeField] Sprite offSprite;
        [SerializeField] Sprite onSprite;
        [SerializeField] Vector2 promptOffset = new Vector2(0f, 2.1f);

        public bool CanInteract => !IsOn;
        public float HoldDuration => 0f;
        public Vector2 PromptPosition => (Vector2)transform.position + promptOffset;

        void Awake()
        {
            GetComponent<Collider2D>().isTrigger = true;
            Refresh();
        }

        public void Interact(PlayerController player)
        {
            if (IsOn) return;
            SetOn(true, false);
            AudioManager.Play(Sfx.Lever, transform.position);
            Refresh();
        }

        public void SetHoldProgress(float progress) { }

        protected override void OnRestoredFromSave() => Refresh();

        void Refresh()
        {
            if (handle != null && onSprite != null && offSprite != null) handle.sprite = IsOn ? onSprite : offSprite;
        }

#if UNITY_EDITOR
        public void EditorSetup(SpriteRenderer renderer, Sprite off, Sprite on)
        {
            handle = renderer; offSprite = off; onSprite = on;
        }
#endif
    }
}
