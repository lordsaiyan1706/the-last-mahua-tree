using System;

namespace MahuaTree.Player
{
    /// <summary>
    /// Engine-independent tuning values for the Traveller's core movement.
    /// Jump physics are authored as designer-friendly values (height + time to apex)
    /// and gravity / launch velocity are derived from them.
    /// </summary>
    [Serializable]
    public struct MovementSettings
    {
        // Horizontal (units / second, units / second²)
        public float MaxRunSpeed;
        public float GroundAcceleration;
        public float GroundDeceleration;
        public float TurnAcceleration;
        public float AirAcceleration;
        public float AirDeceleration;
        public float InputDeadZone;

        // Vertical
        public float JumpHeight;
        public float MinJumpHeight;
        public float TimeToApex;
        /// <summary>Fraction of the remaining rise kept when jump is released (0 = stop dead, 1 = no cut).</summary>
        public float ReleaseRetention;
        public float FallGravityMultiplier;
        public float ApexGravityMultiplier;
        public float ApexVelocityThreshold;
        public float MaxFallSpeed;

        // Forgiveness
        public float CoyoteTime;
        public float JumpBufferTime;

        public float Gravity => 2f * JumpHeight / (TimeToApex * TimeToApex);
        public float JumpVelocity => 2f * JumpHeight / TimeToApex;

        /// <summary>Velocity needed to rise exactly <paramref name="height"/> units under base gravity.</summary>
        public float VelocityForHeight(float height) => (float)Math.Sqrt(2f * Gravity * Math.Max(0f, height));

        public static MovementSettings Default => new MovementSettings
        {
            MaxRunSpeed = 7.0f,
            GroundAcceleration = 70f,
            GroundDeceleration = 90f,
            TurnAcceleration = 140f,
            AirAcceleration = 45f,
            AirDeceleration = 20f,
            InputDeadZone = 0.15f,

            JumpHeight = 2.6f,
            MinJumpHeight = 0.9f,
            TimeToApex = 0.40f,
            ReleaseRetention = 0.35f,
            FallGravityMultiplier = 1.6f,
            ApexGravityMultiplier = 0.55f,
            ApexVelocityThreshold = 1.6f,
            MaxFallSpeed = 18f,

            CoyoteTime = 0.10f,
            JumpBufferTime = 0.12f,
        };
    }

    public struct MovementInput
    {
        /// <summary>-1..1 horizontal intent.</summary>
        public float MoveX;
        /// <summary>True on the single simulation step after the jump button went down.</summary>
        public bool JumpPressed;
        public bool JumpHeld;
    }

    public struct MovementStepResult
    {
        public bool JumpStarted;
        /// <summary>Horizontal velocity to apply this step.</summary>
        public float VelocityX;
        /// <summary>
        /// Vertical velocity to use for position integration this step: the average of the
        /// velocity before and after gravity (trapezoidal integration), which makes the real
        /// jump height match <see cref="MovementSettings.JumpHeight"/> regardless of tick rate.
        /// </summary>
        public float DisplacementVelocityY;
    }

    /// <summary>
    /// Pure C# platformer movement core: acceleration, variable-height jump, coyote time,
    /// jump buffering, asymmetric gravity and apex hang. Contains no Unity types so it can be
    /// unit tested and simulated deterministically. PlayerController owns collisions,
    /// slopes, platforms, climbing and swimming, and feeds this model each physics step.
    /// </summary>
    public sealed class MovementModel
    {
        public MovementSettings Settings;

        public float VelocityX;
        public float VelocityY;

        /// <summary>True while ascending from a player-initiated jump (enables jump cut + apex hang).</summary>
        public bool IsJumping { get; private set; }
        public float CoyoteTimer { get; private set; }
        public float JumpBufferTimer { get; private set; }

        float jumpRise;      // height gained since the current jump started
        bool jumpCutDone;

        public MovementModel(MovementSettings settings)
        {
            Settings = settings;
        }

        public void Reset()
        {
            VelocityX = 0f;
            VelocityY = 0f;
            IsJumping = false;
            CoyoteTimer = 0f;
            JumpBufferTimer = 0f;
        }

        /// <summary>Launch upward from a non-ground context (vine, water surface, ledge hop).</summary>
        /// <param name="allowJumpCut">If true, releasing jump early shortens the arc like a normal jump.</param>
        public void ForceJump(float velocityY, bool allowJumpCut)
        {
            VelocityY = velocityY;
            IsJumping = allowJumpCut;
            jumpRise = 0f;
            jumpCutDone = false;
            CoyoteTimer = 0f;
            JumpBufferTimer = 0f;
        }

        /// <summary>Called by the controller when the head hits a ceiling.</summary>
        public void HitCeiling()
        {
            if (VelocityY > 0f) VelocityY = 0f;
            IsJumping = false;
        }

        public MovementStepResult Step(float dt, in MovementInput input, bool grounded)
        {
            var s = Settings;
            var result = new MovementStepResult();

            // ---- Timers -------------------------------------------------------------
            JumpBufferTimer = input.JumpPressed ? s.JumpBufferTime : Math.Max(0f, JumpBufferTimer - dt);

            bool standing = grounded && VelocityY <= 0.001f;
            if (standing)
            {
                VelocityY = 0f;
                CoyoteTimer = s.CoyoteTime;
                IsJumping = false;
            }
            else
            {
                CoyoteTimer = Math.Max(0f, CoyoteTimer - dt);
            }

            // ---- Horizontal ---------------------------------------------------------
            float move = Math.Abs(input.MoveX) < s.InputDeadZone ? 0f : Clamp(input.MoveX, -1f, 1f);
            float target = move * s.MaxRunSpeed;
            float accel;
            if (standing)
            {
                if (target == 0f) accel = s.GroundDeceleration;
                else if (VelocityX != 0f && Math.Sign(target) != Math.Sign(VelocityX)) accel = s.TurnAcceleration;
                else accel = s.GroundAcceleration;
            }
            else
            {
                accel = target == 0f ? s.AirDeceleration : s.AirAcceleration;
                // Preserve momentum carried from moving platforms while the player pushes the same way.
                if (target != 0f && Math.Sign(target) == Math.Sign(VelocityX) && Math.Abs(VelocityX) > Math.Abs(target))
                    accel = s.AirDeceleration;
            }
            VelocityX = MoveTowards(VelocityX, target, accel * dt);
            result.VelocityX = VelocityX;

            // ---- Jump start ---------------------------------------------------------
            if (JumpBufferTimer > 0f && CoyoteTimer > 0f)
            {
                VelocityY = s.JumpVelocity;
                IsJumping = true;
                jumpRise = 0f;
                jumpCutDone = false;
                JumpBufferTimer = 0f;
                CoyoteTimer = 0f;
                standing = false;
                result.JumpStarted = true;
            }

            if (standing)
            {
                result.DisplacementVelocityY = 0f;
                return result;
            }

            // ---- Variable jump height (release to cut) ------------------------------
            // On release, aim for an apex that keeps a fraction of the remaining rise, but never
            // lower than MinJumpHeight above take-off. A tap therefore gives exactly MinJumpHeight
            // and later releases blend smoothly up to the full JumpHeight.
            if (IsJumping && !jumpCutDone && !input.JumpHeld && VelocityY > 0f)
            {
                float g0 = s.Gravity;
                float remaining = VelocityY * VelocityY / (2f * g0);
                // Retention ramps in over the first MinJumpHeight of rise so very quick taps land on MinJumpHeight.
                float retention = Clamp(s.ReleaseRetention, 0f, 1f) * Clamp(jumpRise / Math.Max(0.01f, s.MinJumpHeight), 0f, 1f);
                float targetApex = Math.Max(s.MinJumpHeight, jumpRise + remaining * retention);
                float keep = Math.Max(0f, targetApex - jumpRise);
                VelocityY = Math.Min(VelocityY, (float)Math.Sqrt(2f * g0 * keep));
                jumpCutDone = true;
            }

            // ---- Gravity ------------------------------------------------------------
            float g = s.Gravity;
            if (VelocityY < 0f && !(IsJumping && input.JumpHeld && -VelocityY < s.ApexVelocityThreshold))
                g *= s.FallGravityMultiplier;
            else if (IsJumping && input.JumpHeld && Math.Abs(VelocityY) < s.ApexVelocityThreshold)
                g *= s.ApexGravityMultiplier;

            float before = VelocityY;
            VelocityY = Math.Max(VelocityY - g * dt, -s.MaxFallSpeed);
            if (VelocityY < -s.ApexVelocityThreshold) IsJumping = false;

            result.DisplacementVelocityY = 0.5f * (before + VelocityY);
            if (IsJumping) jumpRise += result.DisplacementVelocityY * dt;
            return result;
        }

        static float Clamp(float v, float min, float max) => v < min ? min : (v > max ? max : v);

        static float MoveTowards(float current, float target, float maxDelta)
        {
            if (Math.Abs(target - current) <= maxDelta) return target;
            return current + Math.Sign(target - current) * maxDelta;
        }
    }
}
