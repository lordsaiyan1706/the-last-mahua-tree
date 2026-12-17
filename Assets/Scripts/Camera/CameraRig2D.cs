using System.Collections.Generic;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.CameraSystem
{
    /// <summary>
    /// Gameplay camera for side-scrolling platforming:
    /// • horizontal dead zone + velocity-driven look-ahead,
    /// • vertical "platform snapping" (only re-frames on landing, or when the player
    ///   leaves the vertical dead zone / falls fast) so jumps don't bob the screen,
    /// • per-axis damping, world bounds, zoom, cinematic framing zones and trauma shake.
    ///
    /// A custom rig (rather than Cinemachine) keeps platforming framing explicit and
    /// testable; Cinemachine can be layered on top for authored cutscenes in Milestone 3.
    /// Runs after the player so it follows the interpolated transform.
    /// </summary>
    [DefaultExecutionOrder(100)]
    [RequireComponent(typeof(Camera))]
    public sealed class CameraRig2D : MonoBehaviour
    {
        [SerializeField] PlayerController target;

        [Header("Framing")]
        [SerializeField] Vector2 offset = new Vector2(0f, 1.4f);
        [SerializeField] float defaultOrthoSize = 6f;
        [SerializeField] Vector2 deadZone = new Vector2(0.8f, 1.6f);

        [Header("Look-ahead")]
        [SerializeField] float lookAheadDistance = 2.4f;
        [SerializeField] float lookAheadSmoothTime = 0.55f;
        [SerializeField] float lookAheadMinSpeed = 1.5f;

        [Header("Damping")]
        [SerializeField] float horizontalSmoothTime = 0.16f;
        [SerializeField] float verticalSmoothTime = 0.28f;
        [SerializeField] float fastFallSmoothTime = 0.08f;
        [SerializeField] float fastFallSpeed = 10f;
        [SerializeField] float zoomSmoothTime = 0.6f;

        [Header("Bounds")]
        [SerializeField] bool useBounds = true;
        [SerializeField] Rect worldBounds = new Rect(-20f, -10f, 200f, 60f);

        [Header("Shake")]
        [SerializeField] float maxShakeOffset = 0.35f;
        [SerializeField] float maxShakeRoll = 1.2f;
        [SerializeField] float shakeFrequency = 22f;
        [SerializeField] float traumaDecay = 1.6f;

        /// <summary>Global accessibility toggle (settings menu).</summary>
        public static bool ShakeEnabled = true;

        Camera cam;
        Vector2 focus;
        Vector2 focusVelocity;
        float lookAhead;
        float lookAheadVelocity;
        float zoomVelocity;
        float trackedGroundY;
        float trauma;
        float seed;

        readonly List<CameraZone> zones = new List<CameraZone>();

        public Camera Camera => cam;
        public PlayerController Target => target;

        void Awake()
        {
            cam = GetComponent<Camera>();
            cam.orthographic = true;
            seed = Random.value * 100f;
        }

        void Start()
        {
            if (target == null) target = FindFirstObjectByType<PlayerController>();
            if (target != null) target.Teleported += Snap;
            Snap();
        }

        void OnDestroy()
        {
            if (target != null) target.Teleported -= Snap;
        }

        public void SetTarget(PlayerController player)
        {
            if (target != null) target.Teleported -= Snap;
            target = player;
            if (target != null) target.Teleported += Snap;
            Snap();
        }

        public void SetBounds(Rect bounds)
        {
            worldBounds = bounds;
            useBounds = true;
        }

        public void AddTrauma(float amount) => trauma = Mathf.Clamp01(trauma + amount);

        public void RegisterZone(CameraZone zone) { if (!zones.Contains(zone)) zones.Add(zone); }
        public void UnregisterZone(CameraZone zone) => zones.Remove(zone);

        /// <summary>Jump straight to the target with no smoothing (spawn, respawn).</summary>
        public void Snap()
        {
            if (target == null) return;
            Vector2 p = target.transform.position;
            trackedGroundY = p.y;
            focus = p;
            focusVelocity = Vector2.zero;
            lookAhead = 0f;
            lookAheadVelocity = 0f;
            var zone = ActiveZone();
            cam.orthographicSize = zone != null ? zone.orthoSize : defaultOrthoSize;
            Vector2 desired = focus + (zone != null ? zone.offset : offset);
            if (zone != null && zone.lockToCenter) desired = Vector2.Lerp(desired, zone.Center, zone.centerWeight);
            Vector2 pos = ClampToBounds(desired);
            transform.position = new Vector3(pos.x, pos.y, transform.position.z);
        }

        CameraZone ActiveZone()
        {
            CameraZone best = null;
            if (target == null) return null;
            Vector2 p = target.transform.position;
            foreach (var z in zones)
            {
                if (z == null || !z.Contains(p)) continue;
                if (best == null || z.priority > best.priority) best = z;
            }
            return best;
        }

        void LateUpdate()
        {
            if (target == null) return;
            float dt = Time.deltaTime;
            if (dt <= 0f) return; // paused

            Vector2 p = target.transform.position;
            Vector2 v = target.Velocity;
            var zone = ActiveZone();

            // --- Horizontal: dead zone around the focus point.
            float dx = p.x - focus.x;
            float targetFocusX = focus.x;
            if (dx > deadZone.x * 0.5f) targetFocusX = p.x - deadZone.x * 0.5f;
            else if (dx < -deadZone.x * 0.5f) targetFocusX = p.x + deadZone.x * 0.5f;

            // --- Vertical: track the last ground height; follow freely when climbing/swimming.
            bool freeVertical = target.Mode == PlayerMode.Climbing || target.Mode == PlayerMode.Swimming;
            if (target.IsGrounded || freeVertical) trackedGroundY = p.y;
            else if (p.y < trackedGroundY) trackedGroundY = p.y; // falling below the last ledge
            else if (p.y - trackedGroundY > deadZone.y) trackedGroundY = p.y - deadZone.y;
            float targetFocusY = trackedGroundY;

            float ySmooth = v.y < -fastFallSpeed ? fastFallSmoothTime : verticalSmoothTime;
            focus.x = Mathf.SmoothDamp(focus.x, targetFocusX, ref focusVelocity.x, horizontalSmoothTime, Mathf.Infinity, dt);
            focus.y = Mathf.SmoothDamp(focus.y, targetFocusY, ref focusVelocity.y, ySmooth, Mathf.Infinity, dt);

            // --- Look-ahead in the direction of travel.
            float desiredLookAhead = 0f;
            if (Mathf.Abs(v.x) > lookAheadMinSpeed) desiredLookAhead = Mathf.Sign(v.x) * lookAheadDistance;
            else desiredLookAhead = lookAhead; // hold when stopping, avoids swinging back on every pause
            if (zone != null) desiredLookAhead *= zone.lookAheadScale;
            lookAhead = Mathf.SmoothDamp(lookAhead, desiredLookAhead, ref lookAheadVelocity, lookAheadSmoothTime, Mathf.Infinity, dt);

            // --- Zoom.
            float targetSize = zone != null ? zone.orthoSize : defaultOrthoSize;
            cam.orthographicSize = Mathf.SmoothDamp(cam.orthographicSize, targetSize, ref zoomVelocity, zoomSmoothTime, Mathf.Infinity, dt);

            Vector2 frameOffset = zone != null ? zone.offset : offset;
            Vector2 desired = focus + frameOffset + new Vector2(lookAhead, 0f);
            if (zone != null && zone.lockToCenter)
                desired = Vector2.Lerp(desired, zone.Center, zone.centerWeight);

            Vector2 pos = ClampToBounds(desired);

            // --- Shake (trauma², Perlin noise; never affects the focus point).
            Vector3 shake = Vector3.zero;
            float roll = 0f;
            if (trauma > 0f)
            {
                float t = Time.time * shakeFrequency;
                float amount = ShakeEnabled ? trauma * trauma : 0f;
                shake.x = (Mathf.PerlinNoise(seed, t) * 2f - 1f) * maxShakeOffset * amount;
                shake.y = (Mathf.PerlinNoise(seed + 10f, t) * 2f - 1f) * maxShakeOffset * amount;
                roll = (Mathf.PerlinNoise(seed + 20f, t) * 2f - 1f) * maxShakeRoll * amount;
                trauma = Mathf.Max(0f, trauma - traumaDecay * dt);
            }

            transform.position = new Vector3(pos.x + shake.x, pos.y + shake.y, transform.position.z);
            transform.rotation = Quaternion.Euler(0f, 0f, roll);
        }

        Vector2 ClampToBounds(Vector2 p)
        {
            if (!useBounds) return p;
            float halfH = cam.orthographicSize;
            float halfW = halfH * cam.aspect;
            float minX = worldBounds.xMin + halfW, maxX = worldBounds.xMax - halfW;
            float minY = worldBounds.yMin + halfH, maxY = worldBounds.yMax - halfH;
            p.x = minX > maxX ? worldBounds.center.x : Mathf.Clamp(p.x, minX, maxX);
            p.y = minY > maxY ? worldBounds.center.y : Mathf.Clamp(p.y, minY, maxY);
            return p;
        }

        void OnDrawGizmosSelected()
        {
            if (!useBounds) return;
            Gizmos.color = new Color(0.91f, 0.85f, 0.72f, 0.8f);
            Gizmos.DrawWireCube(worldBounds.center, worldBounds.size);
        }
    }
}
