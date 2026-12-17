using MahuaTree.Audio;
using MahuaTree.Core;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    public enum CollectibleKind { MahuaFlower, Feather }

    /// <summary>
    /// Mahua flowers (main path, 3–5 per area) and feathers (hidden, off the main route).
    /// Remembers collection through the save via a unique id.
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class Collectible : MonoBehaviour
    {
        [SerializeField] string id;
        [SerializeField] CollectibleKind kind;
        [SerializeField] Transform visual;
        [SerializeField] float bobHeight = 0.12f;
        [SerializeField] float bobSpeed = 2.2f;
        [SerializeField] float swayDegrees = 6f;

        bool collected;
        float collectTimer;
        Vector3 visualStart;
        float phase;

        public string Id => id;
        public CollectibleKind Kind => kind;

        void Awake()
        {
            GetComponent<Collider2D>().isTrigger = true;
            if (visual == null) visual = transform;
            visualStart = visual.localPosition;
            phase = (transform.position.x * 0.37f) % 6.28f;
        }

        void Start()
        {
            if (GameManager.Instance.Progress.HasCollected(id)) gameObject.SetActive(false);
        }

        void Update()
        {
            float t = Time.time * bobSpeed + phase;
            if (!collected)
            {
                visual.localPosition = visualStart + new Vector3(0f, Mathf.Sin(t) * bobHeight, 0f);
                visual.localRotation = Quaternion.Euler(0f, 0f, Mathf.Sin(t * 0.7f) * swayDegrees);
                return;
            }

            // Collect animation: rise, swell, fade.
            collectTimer += Time.deltaTime;
            float k = collectTimer / 0.35f;
            visual.localPosition = visualStart + new Vector3(0f, k * 0.8f, 0f);
            visual.localScale = Vector3.one * (1f + k * 0.5f);
            if (visual.TryGetComponent(out SpriteRenderer sr)) sr.color = new Color(1f, 1f, 1f, 1f - k);
            if (k >= 1f) gameObject.SetActive(false);
        }

        void OnTriggerEnter2D(Collider2D other)
        {
            if (collected || other.GetComponent<PlayerController>() == null) return;
            collected = true;
            GameManager.Instance.Collect(this);
            AudioManager.Play(kind == CollectibleKind.MahuaFlower ? Sfx.CollectFlower : Sfx.CollectFeather, transform.position);
        }

#if UNITY_EDITOR
        public void EditorSetup(string newId, CollectibleKind newKind, Transform newVisual)
        {
            id = newId; kind = newKind; visual = newVisual;
        }
#endif
    }
}
