using UnityEngine;

namespace MahuaTree.CameraSystem
{
    /// <summary>
    /// Trigger area that overrides camera framing while the player is inside: wider shots
    /// for vistas, tighter shots for intimate moments, or a weighted pull toward a landmark
    /// (e.g. framing the Mahua tree or a hidden passage). Highest priority wins.
    /// </summary>
    [RequireComponent(typeof(BoxCollider2D))]
    public sealed class CameraZone : MonoBehaviour
    {
        public int priority;
        public float orthoSize = 7f;
        public Vector2 offset = new Vector2(0f, 1.4f);
        [Range(0f, 2f)] public float lookAheadScale = 1f;
        [Tooltip("Pull the camera toward this zone's framing point.")] public bool lockToCenter;
        [Range(0f, 1f)] public float centerWeight = 0.6f;
        [Tooltip("World-space point to frame; defaults to the zone's centre.")] public Transform framingPoint;

        BoxCollider2D area;
        CameraRig2D rig;

        public Vector2 Center => framingPoint != null ? (Vector2)framingPoint.position : (Vector2)area.bounds.center;

        void Awake()
        {
            area = GetComponent<BoxCollider2D>();
            area.isTrigger = true;
        }

        void OnEnable()
        {
            rig = FindFirstObjectByType<CameraRig2D>();
            if (rig != null) rig.RegisterZone(this);
        }

        void OnDisable()
        {
            if (rig != null) rig.UnregisterZone(this);
        }

        public bool Contains(Vector2 point) => area.bounds.Contains(new Vector3(point.x, point.y, area.bounds.center.z));

        void OnDrawGizmos()
        {
            var box = GetComponent<BoxCollider2D>();
            if (box == null) return;
            Gizmos.color = new Color(0.08f, 0.24f, 0.23f, 0.5f);
            Gizmos.DrawWireCube(box.bounds.center, box.bounds.size);
        }
    }
}
