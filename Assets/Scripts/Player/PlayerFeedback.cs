using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Player
{
    /// <summary>
    /// Small "game feel" reactions: dust puffs on jump/land/turn, splash motes on water entry,
    /// and a light camera shake on hard landings. Audio hooks will be added with the audio
    /// manager (Milestone 2).
    /// </summary>
    public sealed class PlayerFeedback : MonoBehaviour
    {
        [SerializeField] PlayerController controller;
        [SerializeField] ParticleSystem dust;
        [SerializeField] ParticleSystem splash;
        [SerializeField] float hardLandingTrauma = 0.22f;

        bool wasFacingRight;
        PlayerMode lastMode;

        void Reset() => controller = GetComponent<PlayerController>();

        void OnEnable()
        {
            if (controller == null) controller = GetComponent<PlayerController>();
            controller.Jumped += OnJumped;
            controller.Landed += OnLanded;
            controller.ModeChanged += OnModeChanged;
            wasFacingRight = controller.FacingRight;
        }

        void OnDisable()
        {
            controller.Jumped -= OnJumped;
            controller.Landed -= OnLanded;
            controller.ModeChanged -= OnModeChanged;
        }

        void Update()
        {
            // Skid puff when reversing direction at speed on the ground.
            if (controller.FacingRight != wasFacingRight)
            {
                if (controller.IsGrounded && Mathf.Abs(controller.Velocity.x) > controller.Config.maxRunSpeed * 0.5f) Emit(dust, 4);
                wasFacingRight = controller.FacingRight;
            }
        }

        void OnJumped()
        {
            if (lastMode == PlayerMode.Normal) Emit(dust, 6);
        }

        void OnLanded(float impact)
        {
            if (impact < 3f) return;
            Emit(dust, Mathf.RoundToInt(Mathf.Lerp(4, 14, Mathf.InverseLerp(3f, 16f, impact))));
            if (impact >= controller.Config.hardLandingSpeed)
                LevelContext.Current?.CameraRig?.AddTrauma(hardLandingTrauma);
        }

        void OnModeChanged(PlayerMode mode)
        {
            if (mode == PlayerMode.Swimming || (lastMode == PlayerMode.Swimming && mode == PlayerMode.Normal)) Emit(splash, 14);
            lastMode = mode;
        }

        static void Emit(ParticleSystem ps, int count)
        {
            if (ps == null || count <= 0) return;
            if (!ps.isPlaying) ps.Play();
            ps.Emit(count);
        }
    }
}
