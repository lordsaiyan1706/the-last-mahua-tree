using MahuaTree.Gameplay;
using UnityEngine;

namespace MahuaTree.Environment
{
    /// <summary>
    /// Kinematic platform that travels between waypoints (local offsets from its start).
    /// Exposes its velocity so the player can ride it and inherit momentum when jumping off.
    /// Runs before the player in the physics step so riders read this step's velocity.
    /// </summary>
    [DefaultExecutionOrder(-50)]
    [RequireComponent(typeof(Rigidbody2D))]
    public sealed class MovingPlatform : MonoBehaviour, ISwitchable
    {
        [Tooltip("Waypoints relative to the start position. The platform starts at the first.")]
        public Vector2[] localWaypoints = { Vector2.zero, new Vector2(4f, 0f) };
        public float speed = 2.5f;
        [Tooltip("Pause at each waypoint (s).")] public float waitTime = 0.6f;
        [Tooltip("Ping-pong instead of looping back to the first waypoint.")] public bool pingPong = true;
        [Tooltip("If false the platform waits until Activate() is called (puzzle-driven).")]
        public bool startActive = true;
        [Tooltip("Ease in/out between waypoints.")] public bool smooth = true;

        Rigidbody2D body;
        Vector2 origin;
        int fromIndex;
        int direction = 1;
        float segmentT;
        float waitTimer;
        bool active;

        public Vector2 Velocity { get; private set; }

        void Awake()
        {
            body = GetComponent<Rigidbody2D>();
            body.bodyType = RigidbodyType2D.Kinematic;
            body.interpolation = RigidbodyInterpolation2D.Interpolate;
            origin = body.position;
            active = startActive;
        }

        public void Activate() => active = true;
        public void Deactivate() => active = false;

        /// <summary>Puzzle hook: a lever or plate starts and stops the platform.</summary>
        public void SetSwitched(bool on, bool instant) => active = on;

        int NextIndex()
        {
            int n = localWaypoints.Length;
            if (!pingPong) return (fromIndex + 1) % n;
            int next = fromIndex + direction;
            if (next >= n || next < 0) { direction = -direction; next = fromIndex + direction; }
            return next;
        }

        void FixedUpdate()
        {
            float dt = Time.fixedDeltaTime;
            if (!active || localWaypoints == null || localWaypoints.Length < 2) { Velocity = Vector2.zero; return; }
            if (waitTimer > 0f) { waitTimer -= dt; Velocity = Vector2.zero; return; }

            int toIndex = NextIndex();
            Vector2 a = origin + localWaypoints[fromIndex];
            Vector2 b = origin + localWaypoints[toIndex];
            float length = Mathf.Max(0.0001f, Vector2.Distance(a, b));
            segmentT = Mathf.Min(1f, segmentT + speed * dt / length);
            float eased = smooth ? Mathf.SmoothStep(0f, 1f, segmentT) : segmentT;
            Vector2 target = Vector2.Lerp(a, b, eased);

            Velocity = (target - body.position) / dt;
            body.MovePosition(target);

            if (segmentT >= 1f)
            {
                fromIndex = toIndex;
                segmentT = 0f;
                waitTimer = waitTime;
            }
        }

        void OnDrawGizmosSelected()
        {
            if (localWaypoints == null) return;
            Vector2 basePos = Application.isPlaying ? origin : (Vector2)transform.position;
            Gizmos.color = new Color(0.84f, 0.63f, 0.24f);
            for (int i = 0; i < localWaypoints.Length; i++)
            {
                Gizmos.DrawWireSphere(basePos + localWaypoints[i], 0.15f);
                if (i + 1 < localWaypoints.Length) Gizmos.DrawLine(basePos + localWaypoints[i], basePos + localWaypoints[i + 1]);
            }
        }
    }
}
