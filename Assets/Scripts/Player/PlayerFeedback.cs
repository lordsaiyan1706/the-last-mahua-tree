using MahuaTree.Audio;
using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Player
{
    /// <summary>
    /// Small "game feel" reactions: dust puffs on jump/land/turn, splash motes on water entry,
    /// a light camera shake on hard landings, and the Traveller's sounds (footsteps by distance
    /// travelled, jump, land, splash).
    /// </summary>
    public sealed class PlayerFeedback : MonoBehaviour
    {
        [SerializeField] PlayerController controller;
        [SerializeField] ParticleSystem dust;
        [SerializeField] ParticleSystem splash;
        [SerializeField] float hardLandingTrauma = 0.22f;
        [Tooltip("Distance between footstep sounds when running (u).")]
        [SerializeField] float strideLength = 1.55f;

        bool wasFacingRight;
        PlayerMode lastMode;
        float strideDistance;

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

            // Footsteps: one per stride of ground distance (pushing is slower, so steps space out naturally).
            if (controller.IsGrounded && controller.Mode == PlayerMode.Normal)
            {
                float speed = Mathf.Abs(controller.Velocity.x);
                if (speed > 0.4f)
                {
                    strideDistance += speed * Time.deltaTime;
                    float stride = speed < controller.Config.maxRunSpeed * controller.Config.walkAnimationThreshold
                        ? strideLength * 0.6f : strideLength;
                    if (strideDistance >= stride)
                    {
                        strideDistance = 0f;
                        AudioManager.Play(Sfx.Footstep, transform.position, Mathf.Lerp(0.55f, 1f, speed / controller.Config.maxRunSpeed));
                    }
                }
                else strideDistance = strideLength * 0.5f; // first step comes quickly after starting
            }
        }

        void OnJumped()
        {
            if (lastMode == PlayerMode.Normal) Emit(dust, 6);
            AudioManager.Play(Sfx.Jump, transform.position);
        }

        void OnLanded(float impact)
        {
            if (impact < 3f) return;
            AudioManager.Play(Sfx.Land, transform.position, Mathf.InverseLerp(3f, 14f, impact) * 0.7f + 0.3f);
            Emit(dust, Mathf.RoundToInt(Mathf.Lerp(4, 14, Mathf.InverseLerp(3f, 16f, impact))));
            if (impact >= controller.Config.hardLandingSpeed)
                LevelContext.Current?.CameraRig?.AddTrauma(hardLandingTrauma);
        }

        void OnModeChanged(PlayerMode mode)
        {
            if (mode == PlayerMode.Swimming || (lastMode == PlayerMode.Swimming && mode == PlayerMode.Normal))
            {
                Emit(splash, 14);
                AudioManager.Play(Sfx.Splash, transform.position);
            }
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
