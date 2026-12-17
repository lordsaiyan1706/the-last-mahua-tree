using UnityEngine;

namespace MahuaTree.Environment
{
    /// <summary>
    /// A trigger region the Traveller can climb (vines, hanging roots, rope ladders).
    /// The trigger's bounds define the climbable extent; the player snaps to its centre line
    /// unless <see cref="allowHorizontal"/> is set (e.g. a wide net of roots).
    /// </summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class Climbable : MonoBehaviour
    {
        [Tooltip("Allow moving sideways while climbing (wide root walls). Vines/ropes leave this off.")]
        public bool allowHorizontal;

        Collider2D area;

        public Bounds Bounds => area.bounds;
        public float CenterX => area.bounds.center.x;
        public float TopY => area.bounds.max.y;
        public float BottomY => area.bounds.min.y;

        void Awake()
        {
            area = GetComponent<Collider2D>();
            area.isTrigger = true;
        }

        public bool Contains(Vector2 point) => area.OverlapPoint(point);
    }
}
