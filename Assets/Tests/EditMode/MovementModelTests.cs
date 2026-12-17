using System;
using MahuaTree.Player;
using NUnit.Framework;

namespace MahuaTree.Tests
{
    /// <summary>
    /// Deterministic simulations of the movement core. Pure NUnit (no UnityEngine types) so
    /// they run in Unity's Test Runner and headless via Tools/CompileCheck.
    /// </summary>
    public class MovementModelTests
    {
        const float Dt = 1f / 60f;

        /// <summary>Flat ground at y = 0; integrates position the same way the Rigidbody does.</summary>
        sealed class Sim
        {
            public readonly MovementModel Model;
            public float X, Y;
            public bool GroundExists = true;
            public float Time;

            public Sim(MovementSettings s) { Model = new MovementModel(s); }

            public bool Grounded => GroundExists && Y <= 0.0001f;

            public MovementStepResult Step(float moveX = 0f, bool press = false, bool held = false, float dt = Dt)
            {
                var r = Model.Step(dt, new MovementInput { MoveX = moveX, JumpPressed = press, JumpHeld = held }, Grounded);
                X += r.VelocityX * dt;
                Y += r.DisplacementVelocityY * dt;
                if (GroundExists && Y < 0f) { Y = 0f; if (Model.VelocityY < 0f) Model.VelocityY = 0f; }
                Time += dt;
                return r;
            }
        }

        static MovementSettings NoHang()
        {
            var s = MovementSettings.Default;
            s.ApexGravityMultiplier = 1f;
            return s;
        }

        static float SimulateApex(MovementSettings s, int holdFrames, float dt = Dt)
        {
            var sim = new Sim(s);
            sim.Step(dt: dt); // settle on ground
            float maxY = 0f;
            for (int i = 0; i < (int)(3f / dt); i++)
            {
                sim.Step(press: i == 0, held: i < holdFrames, dt: dt);
                maxY = Math.Max(maxY, sim.Y);
                if (i > 2 && sim.Grounded) break;
            }
            return maxY;
        }

        [Test]
        public void FullJump_ReachesConfiguredHeight()
        {
            var s = NoHang();
            float apex = SimulateApex(s, holdFrames: 1000);
            Assert.That(apex, Is.EqualTo(s.JumpHeight).Within(s.JumpHeight * 0.01f));
        }

        [Test]
        public void ApexHang_AddsOnlyALittleHeight()
        {
            var s = MovementSettings.Default;
            float apex = SimulateApex(s, holdFrames: 1000);
            Assert.That(apex, Is.GreaterThanOrEqualTo(s.JumpHeight * 0.99f));
            Assert.That(apex, Is.LessThanOrEqualTo(s.JumpHeight * 1.12f));
        }

        [Test]
        public void TapJump_ReachesMinimumHeight()
        {
            var s = NoHang();
            float apex = SimulateApex(s, holdFrames: 1);
            Assert.That(apex, Is.EqualTo(s.MinJumpHeight).Within(s.MinJumpHeight * 0.05f));
        }

        [Test]
        public void ReleasingMidJump_GivesIntermediateHeight()
        {
            var s = NoHang();
            float apex = SimulateApex(s, holdFrames: 10);
            Assert.That(apex, Is.GreaterThan(s.MinJumpHeight * 1.05f));
            Assert.That(apex, Is.LessThan(s.JumpHeight * 0.98f));
        }

        [Test]
        public void JumpHeight_IsIndependentOfTickRate()
        {
            var s = NoHang();
            float at50 = SimulateApex(s, 100000, 1f / 50f);
            float at120 = SimulateApex(s, 100000, 1f / 120f);
            Assert.That(at50, Is.EqualTo(at120).Within(s.JumpHeight * 0.02f));
        }

        [Test]
        public void TimeToApex_MatchesConfig()
        {
            var s = NoHang();
            var sim = new Sim(s);
            sim.Step();
            float t = 0f;
            sim.Step(press: true, held: true);
            while (sim.Model.VelocityY > 0f && t < 2f) { sim.Step(held: true); t += Dt; }
            Assert.That(t, Is.EqualTo(s.TimeToApex).Within(Dt * 1.5f));
        }

        [Test]
        public void CoyoteTime_AllowsLateJumpAfterLeavingLedge()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            sim.Step();
            sim.GroundExists = false; // walked off the edge
            int frames = (int)(s.CoyoteTime / Dt) - 1;
            for (int i = 0; i < frames; i++) sim.Step();
            var r = sim.Step(press: true, held: true);
            Assert.IsTrue(r.JumpStarted, "jump inside the coyote window should start");
        }

        [Test]
        public void CoyoteTime_Expires()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            sim.Step();
            sim.GroundExists = false;
            int frames = (int)(s.CoyoteTime / Dt) + 2;
            for (int i = 0; i < frames; i++) sim.Step();
            var r = sim.Step(press: true, held: true);
            Assert.IsFalse(r.JumpStarted);
        }

        [Test]
        public void JumpBuffer_JumpsOnLanding()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s) { Y = 3f };
            // Fall until a few frames before touching down, then press.
            bool pressed = false, jumped = false;
            for (int i = 0; i < 300 && !jumped; i++)
            {
                float nextY = sim.Y + sim.Model.VelocityY * Dt * 4f; // ~4 frames ahead
                bool press = !pressed && nextY <= 0f && sim.Y > 0f;
                if (press) pressed = true;
                var r = sim.Step(press: press, held: pressed);
                jumped = r.JumpStarted;
            }
            Assert.IsTrue(pressed, "test never pressed jump");
            Assert.IsTrue(jumped, "buffered jump should fire when landing");
        }

        [Test]
        public void JumpBuffer_Expires()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            sim.GroundExists = false;
            sim.Y = 5f;
            sim.Step(press: true, held: true);
            int frames = (int)(s.JumpBufferTime / Dt) + 2;
            for (int i = 0; i < frames; i++) sim.Step(held: true);
            sim.GroundExists = true;
            sim.Y = 0f;
            sim.Model.VelocityY = 0f;
            var r = sim.Step(held: true);
            Assert.IsFalse(r.JumpStarted);
        }

        [Test]
        public void NoDoubleJump()
        {
            var sim = new Sim(MovementSettings.Default);
            sim.Step();
            sim.Step(press: true, held: true);
            for (int i = 0; i < 12; i++) sim.Step(held: true);
            var r = sim.Step(press: true, held: true);
            Assert.IsFalse(r.JumpStarted);
        }

        [Test]
        public void Run_ReachesMaxSpeedQuickly()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            int frames = 0;
            while (sim.Model.VelocityX < s.MaxRunSpeed && frames < 600) { sim.Step(moveX: 1f); frames++; }
            float expected = s.MaxRunSpeed / s.GroundAcceleration;
            Assert.That(frames * Dt, Is.LessThanOrEqualTo(expected + Dt * 1.01f));
            Assert.That(frames * Dt, Is.LessThan(0.15f), "should feel immediate (< 150 ms)");
        }

        [Test]
        public void Stop_DoesNotSlide()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            for (int i = 0; i < 60; i++) sim.Step(moveX: 1f);
            float startX = sim.X;
            for (int i = 0; i < 60; i++) sim.Step();
            Assert.That(sim.Model.VelocityX, Is.EqualTo(0f));
            Assert.That(sim.X - startX, Is.LessThan(0.35f), "stopping distance from full speed");
        }

        [Test]
        public void TurnAround_IsFasterThanStopAndGo()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            for (int i = 0; i < 60; i++) sim.Step(moveX: 1f);
            int frames = 0;
            while (sim.Model.VelocityX > 0f && frames < 120) { sim.Step(moveX: -1f); frames++; }
            Assert.That(frames * Dt, Is.LessThanOrEqualTo(s.MaxRunSpeed / s.TurnAcceleration + Dt * 1.01f));
        }

        [Test]
        public void Fall_IsClampedToMaxFallSpeed()
        {
            var s = MovementSettings.Default;
            var sim = new Sim(s) { GroundExists = false, Y = 100f };
            for (int i = 0; i < 600; i++) sim.Step();
            Assert.That(sim.Model.VelocityY, Is.EqualTo(-s.MaxFallSpeed).Within(1e-4f));
        }

        [Test]
        public void DeadZone_IgnoresStickDrift()
        {
            var sim = new Sim(MovementSettings.Default);
            for (int i = 0; i < 60; i++) sim.Step(moveX: 0.1f);
            Assert.That(sim.Model.VelocityX, Is.EqualTo(0f));
        }

        [Test]
        public void AirControl_IsWeakerThanGroundControl()
        {
            var s = MovementSettings.Default;
            Assert.That(s.AirAcceleration, Is.LessThan(s.GroundAcceleration));
            var sim = new Sim(s) { GroundExists = false, Y = 50f };
            for (int i = 0; i < 6; i++) sim.Step(moveX: 1f);
            Assert.That(sim.Model.VelocityX, Is.EqualTo(Math.Min(s.MaxRunSpeed, s.AirAcceleration * 6 * Dt)).Within(1e-3f));
        }

        [Test]
        public void JumpDistance_ClearsAFourUnitGapAtFullSpeed()
        {
            // Level-design contract: a 4-unit gap is the longest standard jump (see GAME_DESIGN_DOCUMENT.md).
            var s = MovementSettings.Default;
            var sim = new Sim(s);
            for (int i = 0; i < 60; i++) sim.Step(moveX: 1f);
            float startX = sim.X;
            sim.Step(moveX: 1f, press: true, held: true);
            for (int i = 0; i < 300 && !sim.Grounded; i++) sim.Step(moveX: 1f, held: true);
            Assert.That(sim.X - startX, Is.GreaterThan(4.5f));
        }
    }
}
