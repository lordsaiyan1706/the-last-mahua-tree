using UnityEngine;

namespace MahuaTree.Player
{
    /// <summary>
    /// Shape-casts the player's own collider to detect ground, walls and ceilings.
    /// Collider2D.Cast ignores the caster, so no dedicated "Player" layer is required.
    /// One-way platforms (colliders used by a PlatformEffector2D) only count as ground.
    /// </summary>
    public sealed class CollisionProbe
    {
        readonly Collider2D shape;
        readonly RaycastHit2D[] hits = new RaycastHit2D[12];
        readonly Collider2D[] overlaps = new Collider2D[8];
        ContactFilter2D filter;
        float minGroundNormalY;

        public bool Grounded { get; private set; }
        public Vector2 GroundNormal { get; private set; } = Vector2.up;
        public Collider2D GroundCollider { get; private set; }

        /// <summary>The collider hit by the last successful <see cref="ProbeWall"/>.</summary>
        public Collider2D WallCollider { get; private set; }

        /// <summary>A collider temporarily ignored (dropping through a one-way platform).</summary>
        public Collider2D Ignored { get; set; }

        public CollisionProbe(Collider2D shape)
        {
            this.shape = shape;
        }

        public void Configure(LayerMask mask, float maxSlopeAngle)
        {
            filter = new ContactFilter2D { useTriggers = false };
            filter.SetLayerMask(mask);
            minGroundNormalY = Mathf.Cos(maxSlopeAngle * Mathf.Deg2Rad) - 0.001f;
        }

        public void ProbeGround(float distance)
        {
            Grounded = false;
            GroundNormal = Vector2.up;
            GroundCollider = null;

            int count = shape.Cast(Vector2.down, filter, hits, distance);
            float bestNormalY = -1f;
            for (int i = 0; i < count; i++)
            {
                var h = hits[i];
                if (h.collider == Ignored) continue;
                if (h.normal.y < minGroundNormalY) continue;
                if (h.normal.y > bestNormalY)
                {
                    bestNormalY = h.normal.y;
                    Grounded = true;
                    GroundNormal = h.normal;
                    GroundCollider = h.collider;
                }
            }
        }

        public bool GroundIsOneWay => GroundCollider != null && GroundCollider.usedByEffector &&
                                      GroundCollider.TryGetComponent(out PlatformEffector2D e) && e.useOneWay;

        /// <summary>True if a solid wall blocks movement in <paramref name="direction"/> (±1).</summary>
        public bool ProbeWall(float direction, float distance)
        {
            WallCollider = null;
            int count = shape.Cast(new Vector2(Mathf.Sign(direction), 0f), filter, hits, distance);
            for (int i = 0; i < count; i++)
            {
                var h = hits[i];
                if (h.collider == Ignored || h.collider.usedByEffector) continue;
                if (Mathf.Abs(h.normal.x) > 0.75f)
                {
                    WallCollider = h.collider;
                    return true;
                }
            }
            return false;
        }

        /// <summary>True if a solid ceiling is within <paramref name="distance"/> above.</summary>
        public bool ProbeCeiling(float distance) => ProbeCeiling(Vector2.zero, distance);

        /// <summary>Ceiling test from a horizontally offset position (used for corner correction).</summary>
        public bool ProbeCeiling(Vector2 offset, float distance)
        {
            int count;
            if (offset == Vector2.zero)
            {
                count = shape.Cast(Vector2.up, filter, hits, distance);
            }
            else
            {
                // Cast a box matching the collider bounds at the offset position.
                var b = shape.bounds;
                count = Physics2D.BoxCast((Vector2)b.center + offset, (Vector2)b.size * 0.98f, 0f, Vector2.up, filter, hits, distance);
            }
            for (int i = 0; i < count; i++)
            {
                var h = hits[i];
                if (h.collider == shape || h.collider == Ignored || h.collider.usedByEffector) continue;
                if (h.normal.y < -0.5f) return true;
            }
            return false;
        }

        /// <summary>True if the collider's bounds, moved by offset, overlap solid geometry.</summary>
        public bool Overlaps(Vector2 offset)
        {
            var b = shape.bounds;
            int count = Physics2D.OverlapBox((Vector2)b.center + offset, (Vector2)b.size * 0.96f, 0f, filter, overlaps);
            for (int i = 0; i < count; i++)
            {
                var c = overlaps[i];
                if (c == shape || c == Ignored || c.usedByEffector) continue;
                return true;
            }
            return false;
        }
    }
}
