using UnityEngine;

namespace MahuaTree.Player
{
    /// <summary>
    /// Presentation only: maps <see cref="PlayerController.AnimState"/> to Animator states
    /// (one state per <see cref="PlayerAnimState"/> name, no transition graph needed),
    /// handles facing, and adds procedural squash &amp; stretch on jump/land.
    /// Lives on the root; drives the "Visual" child so physics and art stay decoupled.
    /// </summary>
    [DefaultExecutionOrder(50)]
    public sealed class PlayerAnimator : MonoBehaviour
    {
        [SerializeField] PlayerController controller;
        [SerializeField] Animator animator;
        [SerializeField] SpriteRenderer spriteRenderer;
        [SerializeField] Transform visualRoot;

        [Header("Squash & Stretch")]
        [SerializeField] float jumpStretch = 0.12f;
        [SerializeField] float landSquash = 0.16f;
        [SerializeField] float squashRecovery = 10f;

        static readonly int[] StateHashes = BuildHashes();
        PlayerAnimState current = (PlayerAnimState)(-1);
        Vector2 squash = Vector2.one;
        Vector3 baseScale = Vector3.one;

        static int[] BuildHashes()
        {
            var names = System.Enum.GetNames(typeof(PlayerAnimState));
            var hashes = new int[names.Length];
            for (int i = 0; i < names.Length; i++) hashes[i] = Animator.StringToHash(names[i]);
            return hashes;
        }

        void Reset()
        {
            controller = GetComponent<PlayerController>();
            animator = GetComponentInChildren<Animator>();
            spriteRenderer = GetComponentInChildren<SpriteRenderer>();
            if (spriteRenderer != null) visualRoot = spriteRenderer.transform;
        }

        void Awake()
        {
            if (controller == null) controller = GetComponent<PlayerController>();
            if (visualRoot != null) baseScale = visualRoot.localScale;
        }

        void OnEnable()
        {
            controller.Jumped += OnJumped;
            controller.Landed += OnLanded;
        }

        void OnDisable()
        {
            controller.Jumped -= OnJumped;
            controller.Landed -= OnLanded;
        }

        void OnJumped() => squash = new Vector2(1f - jumpStretch, 1f + jumpStretch);

        void OnLanded(float impact)
        {
            float t = Mathf.InverseLerp(4f, controller.Config.hardLandingSpeed, impact);
            if (t <= 0f) return;
            float s = landSquash * t;
            squash = new Vector2(1f + s, 1f - s);
        }

        void Update()
        {
            var state = controller.AnimState;
            if (state != current && animator != null && animator.runtimeAnimatorController != null)
            {
                animator.Play(StateHashes[(int)state], 0, 0f);
                current = state;
            }

            if (animator != null)
            {
                // Hold the climb/swim pose when not moving instead of looping in place.
                bool holdPose = (state == PlayerAnimState.Climb && controller.Velocity.sqrMagnitude < 0.05f) ||
                                (state == PlayerAnimState.Swim && controller.MoveInput.sqrMagnitude < 0.02f) ||
                                (state == PlayerAnimState.Push && Mathf.Abs(controller.Velocity.x) < 0.1f);
                animator.speed = holdPose ? (state == PlayerAnimState.Climb ? 0f : 0.35f) : 1f;
            }

            if (spriteRenderer != null) spriteRenderer.flipX = !controller.FacingRight;

            if (visualRoot != null)
            {
                squash = Vector2.Lerp(squash, Vector2.one, 1f - Mathf.Exp(-squashRecovery * Time.deltaTime));
                visualRoot.localScale = new Vector3(baseScale.x * squash.x, baseScale.y * squash.y, baseScale.z);
            }
        }
    }
}
