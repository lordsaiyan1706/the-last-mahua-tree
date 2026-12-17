using UnityEngine;

namespace MahuaTree.Environment
{
    /// <summary>
    /// A swimmable body of water. The top of the trigger is the surface. An optional current
    /// pushes swimmers (used for rivers and channels in Chapter 2). The surface can be raised
    /// or lowered at runtime by puzzles via <see cref="SetSurfaceHeight"/>.
    /// </summary>
    [RequireComponent(typeof(BoxCollider2D))]
    public sealed class WaterVolume : MonoBehaviour
    {
        [Tooltip("Constant flow applied to swimmers (units/s).")]
        public Vector2 current;

        [Tooltip("Optional visual that is resized with the water level.")]
        public SpriteRenderer surfaceVisual;

        BoxCollider2D area;

        public float SurfaceY => area.bounds.max.y;
        public Bounds Bounds => area.bounds;

        void Awake()
        {
            area = GetComponent<BoxCollider2D>();
            area.isTrigger = true;
        }

        public bool Contains(Vector2 point) => area.OverlapPoint(point);

        /// <summary>Move the surface to a world-space height, keeping the bottom fixed.</summary>
        public void SetSurfaceHeight(float worldY)
        {
            var b = area.bounds;
            float height = Mathf.Max(0.1f, worldY - b.min.y);
            var scale = transform.lossyScale;
            area.size = new Vector2(area.size.x, height / Mathf.Abs(scale.y));
            area.offset = new Vector2(area.offset.x, (b.min.y + height * 0.5f - transform.position.y) / Mathf.Abs(scale.y));
        }
    }
}
