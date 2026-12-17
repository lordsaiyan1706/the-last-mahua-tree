using UnityEngine;

namespace MahuaTree.Player
{
    /// <summary>
    /// All Traveller movement tuning in one asset, so feel can be iterated in Play Mode
    /// (values are re-read every physics step while in the editor).
    /// Create via Assets ▸ Create ▸ Mahua Tree ▸ Movement Config.
    /// </summary>
    [CreateAssetMenu(fileName = "MovementConfig", menuName = "Mahua Tree/Movement Config")]
    public sealed class MovementConfig : ScriptableObject
    {
        [Header("Run")]
        [Tooltip("Top horizontal speed (units/s).")] public float maxRunSpeed = 7.0f;
        [Tooltip("Units/s² when speeding up on ground.")] public float groundAcceleration = 70f;
        [Tooltip("Units/s² when releasing input on ground. Higher = crisper stop, less sliding.")] public float groundDeceleration = 90f;
        [Tooltip("Units/s² when reversing direction on ground.")] public float turnAcceleration = 140f;
        public float airAcceleration = 45f;
        public float airDeceleration = 20f;
        [Range(0f, 0.5f)] public float inputDeadZone = 0.15f;
        [Tooltip("Analogue input below this fraction of max speed plays the walk animation.")]
        [Range(0.1f, 0.9f)] public float walkAnimationThreshold = 0.55f;

        [Header("Jump")]
        [Tooltip("Apex height (units) when the button is held.")] public float jumpHeight = 2.6f;
        [Tooltip("Apex height (units) for a quick tap.")] public float minJumpHeight = 0.9f;
        [Tooltip("Seconds to reach the full-height apex.")] public float timeToApex = 0.40f;
        [Tooltip("Fraction of the remaining rise kept when jump is released early (lower = snappier short hops).")]
        [Range(0f, 1f)] public float releaseRetention = 0.35f;
        public float fallGravityMultiplier = 1.6f;
        [Tooltip("Gravity multiplier near the apex while jump is held (floaty hang time).")]
        public float apexGravityMultiplier = 0.55f;
        public float apexVelocityThreshold = 1.6f;
        public float maxFallSpeed = 18f;

        [Header("Forgiveness")]
        public float coyoteTime = 0.10f;
        public float jumpBufferTime = 0.12f;
        [Tooltip("Max sideways nudge (units) to slip past a ceiling corner when jumping.")]
        public float cornerCorrection = 0.18f;

        [Header("Ground & Walls")]
        public LayerMask collisionMask = ~0;
        [Range(0f, 70f)] public float maxSlopeAngle = 46f;
        public float groundProbeDistance = 0.06f;
        public float wallProbeDistance = 0.04f;
        [Tooltip("Small downward velocity while grounded so the body hugs slopes.")]
        public float groundStickVelocity = 1.5f;
        [Tooltip("Seconds a one-way platform is ignored after down + jump.")]
        public float dropThroughTime = 0.3f;
        [Tooltip("Landing faster than this (units/s) plays the landing animation and feedback.")]
        public float hardLandingSpeed = 11f;

        [Header("Climbing")]
        public float climbSpeed = 3.6f;
        public float climbSideSpeed = 2.4f;
        public float climbSnapRate = 12f;
        [Tooltip("Hop height when climbing off the top of a vine.")] public float climbTopHopHeight = 0.9f;
        [Range(0.5f, 1.2f)] public float climbJumpMultiplier = 0.85f;
        public float climbRegrabDelay = 0.25f;

        [Header("Pushing")]
        [Tooltip("Speed while pushing a block (u/s).")] public float pushSpeed = 2.4f;

        [Header("Swimming")]
        public float swimSpeed = 4.2f;
        public float swimAcceleration = 14f;
        [Tooltip("Speed the body drifts upward when idle underwater.")] public float swimBuoyancy = 0.5f;
        [Tooltip("How deep the body's centre floats below the surface.")] public float surfaceFloatDepth = 0.35f;
        public float surfaceSpring = 6f;
        [Range(0.5f, 1.2f)] public float waterJumpMultiplier = 0.9f;
        [Tooltip("Fraction of entry velocity kept when splashing in.")] [Range(0f, 1f)] public float waterEntryDamping = 0.35f;

        public MovementSettings ToSettings() => new MovementSettings
        {
            MaxRunSpeed = maxRunSpeed,
            GroundAcceleration = groundAcceleration,
            GroundDeceleration = groundDeceleration,
            TurnAcceleration = turnAcceleration,
            AirAcceleration = airAcceleration,
            AirDeceleration = airDeceleration,
            InputDeadZone = inputDeadZone,
            JumpHeight = jumpHeight,
            MinJumpHeight = minJumpHeight,
            TimeToApex = timeToApex,
            ReleaseRetention = releaseRetention,
            FallGravityMultiplier = fallGravityMultiplier,
            ApexGravityMultiplier = apexGravityMultiplier,
            ApexVelocityThreshold = apexVelocityThreshold,
            MaxFallSpeed = maxFallSpeed,
            CoyoteTime = coyoteTime,
            JumpBufferTime = jumpBufferTime,
        };

        void OnValidate()
        {
            maxRunSpeed = Mathf.Max(0.1f, maxRunSpeed);
            jumpHeight = Mathf.Max(0.1f, jumpHeight);
            minJumpHeight = Mathf.Clamp(minJumpHeight, 0.05f, jumpHeight);
            timeToApex = Mathf.Max(0.05f, timeToApex);
            maxFallSpeed = Mathf.Max(1f, maxFallSpeed);
        }
    }
}
