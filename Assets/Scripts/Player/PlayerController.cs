using System;
using System.Collections.Generic;
using MahuaTree.Core;
using MahuaTree.Environment;
using MahuaTree.Gameplay;
using UnityEngine;

namespace MahuaTree.Player
{
    public enum PlayerMode { Normal, Climbing, Swimming, Locked }

    public enum PlayerAnimState { Idle, Walk, Run, Jump, Fall, Land, Climb, Swim, Interact, Hurt, Celebrate, Push }

    /// <summary>
    /// The Traveller's physics body. Owns modes (ground/air, climbing, swimming), collision
    /// probing, slopes, moving platforms and one-way platforms, and delegates the core
    /// run/jump feel to <see cref="MovementModel"/>.
    ///
    /// Gravity is applied by the model, so the Rigidbody2D's gravityScale is 0. Velocity is
    /// written every physics step; Unity's solver resolves penetration.
    /// </summary>
    [RequireComponent(typeof(Rigidbody2D), typeof(CapsuleCollider2D), typeof(PlayerInputReader))]
    public sealed class PlayerController : MonoBehaviour
    {
        [SerializeField] MovementConfig config;

        Rigidbody2D body;
        CapsuleCollider2D capsule;
        PlayerInputReader input;
        CollisionProbe probe;
        MovementModel model;

        readonly List<Climbable> climbables = new List<Climbable>();
        readonly List<WaterVolume> waters = new List<WaterVolume>();

        Climbable activeClimbable;
        WaterVolume activeWater;
        Vector2 swimVelocity;
        float regrabTimer;
        float dropThroughTimer;
        Vector2 carriedPlatformVelocity;
        bool wasGrounded;
        float lowestAirVelocity;
        float landTimer;
        float actionTimer;
        PlayerAnimState actionState;
        PlayerInputFrame frame;

        public MovementConfig Config => config;
        public PlayerMode Mode { get; private set; } = PlayerMode.Normal;
        public bool IsGrounded { get; private set; }
        /// <summary>True while walking into a <see cref="PushableBlock"/> on the ground.</summary>
        public bool IsPushing { get; private set; }
        /// <summary>
        /// Zeroes movement and jump input while true (e.g. holding Interact at a shrine) without
        /// leaving Normal mode, so gravity, ground and platform handling keep working.
        /// </summary>
        public bool HoldStill { get; set; }
        public bool FacingRight { get; private set; } = true;
        public Vector2 Velocity => body.GetVelocity();
        public Vector2 MoveInput => frame.Move;
        public PlayerAnimState AnimState { get; private set; }
        public PlayerInputReader Input => input;
        public bool IsUnderwater => Mode == PlayerMode.Swimming && activeWater != null &&
                                    HeadPosition.y < activeWater.SurfaceY;

        Vector2 Center => capsule.bounds.center;
        Vector2 FeetPosition => new Vector2(capsule.bounds.center.x, capsule.bounds.min.y);
        Vector2 HeadPosition => new Vector2(capsule.bounds.center.x, capsule.bounds.max.y);

        /// <summary>Fired with the downward speed at impact.</summary>
        public event Action<float> Landed;
        public event Action Jumped;
        public event Action<PlayerMode> ModeChanged;
        /// <summary>Fired after a teleport/respawn so cameras can snap instead of sweeping.</summary>
        public event Action Teleported;

        void Awake()
        {
            body = GetComponent<Rigidbody2D>();
            capsule = GetComponent<CapsuleCollider2D>();
            input = GetComponent<PlayerInputReader>();

            if (config == null)
            {
                Debug.LogWarning("PlayerController has no MovementConfig assigned; using defaults.", this);
                config = ScriptableObject.CreateInstance<MovementConfig>();
            }

            body.bodyType = RigidbodyType2D.Dynamic;
            body.gravityScale = 0f;
            body.freezeRotation = true;
            body.interpolation = RigidbodyInterpolation2D.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode2D.Continuous;
            body.sleepMode = RigidbodySleepMode2D.NeverSleep;

            // Zero friction stops the capsule sticking to walls; movement code handles stopping.
            capsule.sharedMaterial = new PhysicsMaterial2D("TravellerNoFriction") { friction = 0f, bounciness = 0f };

            probe = new CollisionProbe(capsule);
            probe.Configure(config.collisionMask, config.maxSlopeAngle);
            model = new MovementModel(config.ToSettings());
        }

        void FixedUpdate()
        {
            float dt = Time.fixedDeltaTime;
#if UNITY_EDITOR
            // Live tuning: re-read the config every step in the editor.
            model.Settings = config.ToSettings();
            probe.Configure(config.collisionMask, config.maxSlopeAngle);
#endif
            frame = Mode == PlayerMode.Locked ? default : input.ReadFrame();
            if (Mode == PlayerMode.Locked) input.ReadFrame(); // discard presses while locked
            if (HoldStill)
            {
                frame.Move = Vector2.zero;
                frame.JumpPressed = false;
                frame.JumpHeld = false;
            }

            regrabTimer = Mathf.Max(0f, regrabTimer - dt);
            landTimer = Mathf.Max(0f, landTimer - dt);
            actionTimer = Mathf.Max(0f, actionTimer - dt);
            UpdateDropThrough(dt);
            RefreshVolumes();

            switch (Mode)
            {
                case PlayerMode.Normal: StepNormal(dt); break;
                case PlayerMode.Climbing: StepClimbing(dt); break;
                case PlayerMode.Swimming: StepSwimming(dt); break;
                case PlayerMode.Locked: StepLocked(dt); break;
            }

            if (Mode != PlayerMode.Climbing && Mathf.Abs(frame.Move.x) > config.inputDeadZone)
                FacingRight = frame.Move.x > 0f;

            AnimState = ResolveAnimState();
        }

        // ---------------------------------------------------------------- Normal (ground + air)

        void StepNormal(float dt)
        {
            probe.ProbeGround(config.groundProbeDistance);
            bool grounded = probe.Grounded && model.VelocityY <= 0.01f;

            Vector2 platformVelocity = Vector2.zero;
            if (grounded && probe.GroundCollider.attachedRigidbody != null &&
                probe.GroundCollider.attachedRigidbody.TryGetComponent(out MovingPlatform platform))
                platformVelocity = platform.Velocity;

            // Leaving the ground: keep the platform's horizontal momentum (feels natural when jumping off).
            if (wasGrounded && !grounded)
            {
                model.VelocityX += carriedPlatformVelocity.x;
                if (model.VelocityY > 0f) model.VelocityY += Mathf.Max(0f, carriedPlatformVelocity.y);
            }

            // Landing feedback.
            if (!wasGrounded && grounded)
            {
                float impact = -lowestAirVelocity;
                if (impact >= config.hardLandingSpeed) landTimer = 0.14f;
                Landed?.Invoke(impact);
            }

            // Climb grab.
            if (TryStartClimb(grounded)) { wasGrounded = false; return; }

            // Drop through one-way platforms: down + jump.
            bool jumpPressed = frame.JumpPressed;
            if (grounded && jumpPressed && frame.Move.y < -0.5f && probe.GroundIsOneWay)
            {
                StartDropThrough(probe.GroundCollider);
                jumpPressed = false;
                grounded = false;
            }

            var step = model.Step(dt, new MovementInput { MoveX = frame.Move.x, JumpPressed = jumpPressed, JumpHeld = frame.JumpHeld }, grounded);
            if (step.JumpStarted)
            {
                grounded = false;
                Jumped?.Invoke();
            }

            // Walls: never push into them (prevents sticking and jitter). Pushable blocks are the
            // exception: walking into one on the ground moves it at pushSpeed.
            float vx = model.VelocityX;
            IsPushing = false;
            if (Mathf.Abs(vx) > 0.01f && probe.ProbeWall(vx, config.wallProbeDistance))
            {
                float dir = Mathf.Sign(vx);
                var block = grounded ? PushableBlockOf(probe.WallCollider) : null;
                bool pushingToward = Mathf.Abs(frame.Move.x) > config.inputDeadZone && Mathf.Sign(frame.Move.x) == dir;
                if (block != null && pushingToward)
                {
                    IsPushing = true;
                    float speed = Mathf.Min(Mathf.Abs(model.VelocityX), config.pushSpeed);
                    if (block.RequestPush(dir * speed)) model.VelocityX = dir * speed;
                    else model.VelocityX = 0f; // block is wedged: strain against it
                }
                else
                {
                    model.VelocityX = 0f;
                }
                vx = model.VelocityX;
            }

            // Ceilings, with corner correction so near-misses slide past ledges instead of bonking.
            float vy = step.DisplacementVelocityY;
            if (model.VelocityY > 0f && probe.ProbeCeiling(Mathf.Max(0.02f, vy * dt + 0.02f)))
            {
                if (!TryCornerCorrect(vy * dt + 0.02f))
                {
                    model.HitCeiling();
                    vy = 0f;
                }
            }

            Vector2 velocity;
            if (grounded)
            {
                // Follow the slope tangent so running down hills doesn't launch the Traveller.
                Vector2 n = probe.GroundNormal;
                Vector2 tangent = new Vector2(n.y, -n.x);
                velocity = tangent * vx;
                velocity.y -= config.groundStickVelocity;
                lowestAirVelocity = 0f;
            }
            else
            {
                velocity = new Vector2(vx, vy);
                lowestAirVelocity = Mathf.Min(lowestAirVelocity, model.VelocityY);
            }

            body.SetVelocity(velocity + platformVelocity);
            carriedPlatformVelocity = platformVelocity;
            IsGrounded = grounded;
            wasGrounded = grounded;
        }

        static PushableBlock PushableBlockOf(Collider2D c)
        {
            if (c == null || c.attachedRigidbody == null) return null;
            return c.attachedRigidbody.TryGetComponent(out PushableBlock block) ? block : null;
        }

        static readonly float[] CornerDirections = { 1f, -1f };

        bool TryCornerCorrect(float distance)
        {
            const int steps = 4;
            for (int i = 1; i <= steps; i++)
            {
                float dx = config.cornerCorrection * i / steps;
                foreach (float dir in CornerDirections)
                {
                    var offset = new Vector2(dx * dir, 0f);
                    if (!probe.Overlaps(offset) && !probe.ProbeCeiling(offset, distance))
                    {
                        body.position += offset;
                        return true;
                    }
                }
            }
            return false;
        }

        void StartDropThrough(Collider2D platform)
        {
            if (probe.Ignored != null) Physics2D.IgnoreCollision(capsule, probe.Ignored, false);
            probe.Ignored = platform;
            Physics2D.IgnoreCollision(capsule, platform, true);
            dropThroughTimer = config.dropThroughTime;
            model.VelocityY = -2f;
        }

        void UpdateDropThrough(float dt)
        {
            if (probe.Ignored == null) return;
            dropThroughTimer -= dt;
            if (dropThroughTimer <= 0f && !capsule.IsTouching(probe.Ignored))
            {
                Physics2D.IgnoreCollision(capsule, probe.Ignored, false);
                probe.Ignored = null;
            }
        }

        // ---------------------------------------------------------------- Climbing

        bool TryStartClimb(bool grounded)
        {
            if (regrabTimer > 0f || climbables.Count == 0) return false;
            float y = frame.Move.y;
            bool wantsUp = y > 0.5f;
            bool wantsDown = y < -0.5f && !grounded;
            if (!wantsUp && !wantsDown) return false;

            Climbable best = null;
            float bestDist = float.MaxValue;
            foreach (var c in climbables)
            {
                if (c == null || !c.Contains(Center)) continue;
                if (wantsUp && FeetPosition.y >= c.TopY - 0.1f) continue; // already at the top
                float d = Mathf.Abs(c.CenterX - Center.x);
                if (d < bestDist) { bestDist = d; best = c; }
            }
            if (best == null) return false;

            activeClimbable = best;
            model.Reset();
            SetMode(PlayerMode.Climbing);
            return true;
        }

        void StepClimbing(float dt)
        {
            var c = activeClimbable;
            if (c == null || !c.Contains(Center)) { ExitClimb(0f, false); return; }

            if (frame.JumpPressed)
            {
                float push = Mathf.Abs(frame.Move.x) > config.inputDeadZone ? Mathf.Sign(frame.Move.x) : 0f;
                ExitClimb(model.Settings.JumpVelocity * config.climbJumpMultiplier, true);
                model.VelocityX = push * config.maxRunSpeed * 0.8f;
                Jumped?.Invoke();
                return;
            }

            float vy = frame.Move.y * config.climbSpeed;
            if (Mathf.Abs(frame.Move.y) < config.inputDeadZone) vy = 0f;

            // Reached the top while climbing up: hop onto the ledge.
            if (vy > 0f && FeetPosition.y >= c.TopY - 0.05f)
            {
                ExitClimb(model.Settings.VelocityForHeight(config.climbTopHopHeight), false);
                float dir = Mathf.Abs(frame.Move.x) > config.inputDeadZone ? Mathf.Sign(frame.Move.x) : (FacingRight ? 1f : -1f);
                model.VelocityX = dir * config.maxRunSpeed * 0.35f;
                return;
            }

            probe.ProbeGround(config.groundProbeDistance);
            if (vy < 0f && probe.Grounded) { ExitClimb(0f, false); return; }

            float vx;
            if (c.allowHorizontal)
            {
                vx = Mathf.Abs(frame.Move.x) > config.inputDeadZone ? frame.Move.x * config.climbSideSpeed : 0f;
                if (Mathf.Abs(vx) > 0f) FacingRight = vx > 0f;
            }
            else
            {
                vx = (c.CenterX - Center.x) * config.climbSnapRate;
            }

            body.SetVelocity(new Vector2(vx, vy));
            IsGrounded = false;
        }

        void ExitClimb(float launchVelocity, bool allowJumpCut)
        {
            activeClimbable = null;
            regrabTimer = config.climbRegrabDelay;
            model.Reset();
            if (launchVelocity > 0f) model.ForceJump(launchVelocity, allowJumpCut);
            wasGrounded = false;
            lowestAirVelocity = 0f;
            SetMode(PlayerMode.Normal);
        }

        // ---------------------------------------------------------------- Swimming

        void RefreshVolumes()
        {
            if (Mode == PlayerMode.Locked) return;

            WaterVolume water = null;
            foreach (var w in waters)
                if (w != null && w.Contains(Center) && Center.y < w.SurfaceY) { water = w; break; }

            // Don't re-capture the body while it is leaping out of the water.
            bool leavingWater = Mode == PlayerMode.Normal && model.VelocityY > 0.1f;
            if (Mode != PlayerMode.Swimming && water != null && !leavingWater)
            {
                if (Mode == PlayerMode.Climbing) { activeClimbable = null; }
                activeWater = water;
                swimVelocity = body.GetVelocity() * config.waterEntryDamping;
                model.Reset();
                SetMode(PlayerMode.Swimming);
            }
            else if (Mode == PlayerMode.Swimming && water == null)
            {
                // Left the water without jumping (walked out of a shallow pool or swept out).
                ExitWater(Mathf.Max(0f, swimVelocity.y));
            }
            else if (water != null)
            {
                activeWater = water;
            }
        }

        void StepSwimming(float dt)
        {
            var w = activeWater;
            if (w == null) { ExitWater(0f); return; }

            float surface = w.SurfaceY;
            float floatY = surface - config.surfaceFloatDepth;
            bool atSurface = Center.y >= floatY - 0.25f;

            Vector2 move = frame.Move;
            if (move.magnitude < config.inputDeadZone) move = Vector2.zero;
            Vector2 target = move * config.swimSpeed;

            if (atSurface && move.y >= -0.1f)
                target.y = (floatY - Center.y) * config.surfaceSpring; // bob at the surface
            else if (move.y == 0f)
                target.y = config.swimBuoyancy;

            if (frame.JumpPressed && atSurface)
            {
                model.Reset();
                model.ForceJump(model.Settings.JumpVelocity * config.waterJumpMultiplier, true);
                model.VelocityX = swimVelocity.x;
                ExitWater(-1f);
                body.SetVelocity(new Vector2(model.VelocityX, model.VelocityY));
                Jumped?.Invoke();
                return;
            }

            swimVelocity = Vector2.MoveTowards(swimVelocity, target, config.swimAcceleration * dt);
            body.SetVelocity(swimVelocity + w.current);
            IsGrounded = false;
        }

        /// <param name="exitVelocityY">Upward velocity to keep; negative means the model already launched.</param>
        void ExitWater(float exitVelocityY)
        {
            activeWater = null;
            if (exitVelocityY >= 0f)
            {
                model.Reset();
                model.VelocityX = swimVelocity.x;
                model.VelocityY = exitVelocityY;
            }
            wasGrounded = false;
            lowestAirVelocity = 0f;
            SetMode(PlayerMode.Normal);
        }

        // ---------------------------------------------------------------- Locked (cutscenes, respawn)

        void StepLocked(float dt)
        {
            // Settle under gravity so a locked player doesn't hang in mid-air during cinematics.
            probe.ProbeGround(config.groundProbeDistance);
            var step = model.Step(dt, default, probe.Grounded && model.VelocityY <= 0.01f);
            body.SetVelocity(new Vector2(0f, step.DisplacementVelocityY));
            IsGrounded = probe.Grounded;
        }

        /// <summary>Freeze player control (cinematics, transitions). Unlock restores normal mode.</summary>
        public void SetLocked(bool locked)
        {
            if (locked && Mode != PlayerMode.Locked)
            {
                activeClimbable = null;
                activeWater = null;
                model.VelocityX = 0f;
                SetMode(PlayerMode.Locked);
            }
            else if (!locked && Mode == PlayerMode.Locked)
            {
                input.ClearLatches();
                SetMode(PlayerMode.Normal);
            }
        }

        // ---------------------------------------------------------------- Public helpers

        public void Teleport(Vector2 feetPosition, bool faceRight = true)
        {
            var offset = (Vector2)transform.position - FeetPosition;
            body.position = feetPosition + offset;
            transform.position = body.position;
            body.SetVelocity(Vector2.zero);
            model.Reset();
            swimVelocity = Vector2.zero;
            activeClimbable = null;
            activeWater = null;
            wasGrounded = false;
            lowestAirVelocity = 0f;
            FacingRight = faceRight;
            input.ClearLatches();
            if (Mode != PlayerMode.Locked) SetMode(PlayerMode.Normal);
            Physics2D.SyncTransforms();
            Teleported?.Invoke();
        }

        /// <summary>Turn to face a direction (used by scripted moments while locked).</summary>
        public void Face(bool right) => FacingRight = right;

        /// <summary>Knock the player away from a hazard.</summary>
        public void Knockback(Vector2 direction, float strength)
        {
            if (Mode == PlayerMode.Climbing) ExitClimb(0f, false);
            if (Mode == PlayerMode.Swimming) { swimVelocity = direction.normalized * strength; return; }
            model.VelocityX = direction.x * strength;
            model.ForceJump(Mathf.Max(0.5f, direction.y) * strength * 0.8f, false);
            wasGrounded = false;
        }

        /// <summary>Play a one-shot animation state (Hurt, Interact, Celebrate) for a duration.</summary>
        public void PlayAction(PlayerAnimState state, float duration)
        {
            actionState = state;
            actionTimer = duration;
        }

        void SetMode(PlayerMode mode)
        {
            if (Mode == mode) return;
            Mode = mode;
            IsPushing = false;
            ModeChanged?.Invoke(mode);
        }

        PlayerAnimState ResolveAnimState()
        {
            if (actionTimer > 0f) return actionState;
            switch (Mode)
            {
                case PlayerMode.Climbing: return PlayerAnimState.Climb;
                case PlayerMode.Swimming: return PlayerAnimState.Swim;
            }
            if (!IsGrounded) return model.VelocityY > 0.1f ? PlayerAnimState.Jump : PlayerAnimState.Fall;
            if (IsPushing) return PlayerAnimState.Push;
            float speed = Mathf.Abs(model.VelocityX);
            if (speed < 0.2f) return landTimer > 0f ? PlayerAnimState.Land : PlayerAnimState.Idle;
            return speed < config.maxRunSpeed * config.walkAnimationThreshold ? PlayerAnimState.Walk : PlayerAnimState.Run;
        }

        // ---------------------------------------------------------------- Trigger bookkeeping

        void OnTriggerEnter2D(Collider2D other)
        {
            if (other.TryGetComponent(out Climbable c) && !climbables.Contains(c)) climbables.Add(c);
            if (other.TryGetComponent(out WaterVolume w) && !waters.Contains(w)) waters.Add(w);
        }

        void OnTriggerExit2D(Collider2D other)
        {
            if (other.TryGetComponent(out Climbable c)) climbables.Remove(c);
            if (other.TryGetComponent(out WaterVolume w)) waters.Remove(w);
        }

#if UNITY_EDITOR
        void OnDrawGizmos()
        {
            if (!Application.isPlaying || capsule == null) return;
            Gizmos.color = IsGrounded ? Color.green : Color.red;
            Gizmos.DrawWireSphere(FeetPosition, 0.08f);
        }
#endif
    }
}
