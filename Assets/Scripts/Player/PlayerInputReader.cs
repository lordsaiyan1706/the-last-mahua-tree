using UnityEngine;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace MahuaTree.Player
{
    public struct PlayerInputFrame
    {
        public Vector2 Move;
        public bool JumpPressed;
        public bool JumpHeld;
        public bool InteractHeld;
    }

    /// <summary>
    /// Reads keyboard + gamepad input. Actions are defined in code so the project has no
    /// hand-authored .inputactions asset to keep in sync; bindings can be moved to an asset
    /// later when rebinding UI is added (Milestone 6).
    /// Button presses are latched in Update and consumed once by the physics step, so a tap
    /// is never lost between FixedUpdates.
    /// Falls back to the legacy Input Manager when the Input System backend is disabled.
    /// </summary>
    [DefaultExecutionOrder(-100)]
    public sealed class PlayerInputReader : MonoBehaviour
    {
        bool jumpLatched;
        bool interactLatched;
        bool pauseLatched;

        public bool InputEnabled { get; set; } = true;

#if ENABLE_INPUT_SYSTEM
        InputAction move, jump, interact, pause;

        void Awake()
        {
            move = new InputAction("Move", InputActionType.Value, expectedControlType: "Vector2");
            move.AddCompositeBinding("2DVector")
                .With("Up", "<Keyboard>/w").With("Down", "<Keyboard>/s")
                .With("Left", "<Keyboard>/a").With("Right", "<Keyboard>/d");
            move.AddCompositeBinding("2DVector")
                .With("Up", "<Keyboard>/upArrow").With("Down", "<Keyboard>/downArrow")
                .With("Left", "<Keyboard>/leftArrow").With("Right", "<Keyboard>/rightArrow");
            move.AddBinding("<Gamepad>/leftStick");
            move.AddBinding("<Gamepad>/dpad");

            jump = new InputAction("Jump", InputActionType.Button);
            jump.AddBinding("<Keyboard>/space");
            jump.AddBinding("<Keyboard>/k");
            jump.AddBinding("<Gamepad>/buttonSouth");

            interact = new InputAction("Interact", InputActionType.Button);
            interact.AddBinding("<Keyboard>/e");
            interact.AddBinding("<Keyboard>/j");
            interact.AddBinding("<Gamepad>/buttonWest");

            pause = new InputAction("Pause", InputActionType.Button);
            pause.AddBinding("<Keyboard>/escape");
            pause.AddBinding("<Keyboard>/p");
            pause.AddBinding("<Gamepad>/start");
        }

        void OnEnable() { move.Enable(); jump.Enable(); interact.Enable(); pause.Enable(); }
        void OnDisable() { move.Disable(); jump.Disable(); interact.Disable(); pause.Disable(); }
        void OnDestroy() { move.Dispose(); jump.Dispose(); interact.Dispose(); pause.Dispose(); }

        Vector2 RawMove => move.ReadValue<Vector2>();
        bool RawJumpHeld => jump.IsPressed();
        bool RawInteractHeld => interact.IsPressed();

        void Update()
        {
            if (jump.WasPressedThisFrame()) jumpLatched = true;
            if (interact.WasPressedThisFrame()) interactLatched = true;
            if (pause.WasPressedThisFrame()) pauseLatched = true;
        }
#else
        Vector2 RawMove => new Vector2(Input.GetAxisRaw("Horizontal"), Input.GetAxisRaw("Vertical"));
        bool RawJumpHeld => Input.GetButton("Jump");
        bool RawInteractHeld => Input.GetKey(KeyCode.E) || Input.GetKey(KeyCode.J);

        void Update()
        {
            if (Input.GetButtonDown("Jump")) jumpLatched = true;
            if (Input.GetKeyDown(KeyCode.E) || Input.GetKeyDown(KeyCode.J)) interactLatched = true;
            if (Input.GetKeyDown(KeyCode.Escape) || Input.GetKeyDown(KeyCode.P)) pauseLatched = true;
        }
#endif

        /// <summary>Called once per physics step. Consumes latched presses.</summary>
        public PlayerInputFrame ReadFrame()
        {
            var frame = new PlayerInputFrame();
            if (InputEnabled)
            {
                frame.Move = Vector2.ClampMagnitude(RawMove, 1f);
                frame.JumpPressed = jumpLatched;
                frame.JumpHeld = RawJumpHeld;
                frame.InteractHeld = RawInteractHeld;
            }
            jumpLatched = false;
            // Interact presses are consumed by PlayerInteractor (Update rate), not the physics step.
            return frame;
        }

        /// <summary>Interact state for Update-rate readers (the interactor), without consuming latches.</summary>
        public bool InteractHeldNow => InputEnabled && RawInteractHeld;

        /// <summary>Consumes a buffered interact press (used by <see cref="PlayerInteractor"/>).</summary>
        public bool ConsumeInteract()
        {
            bool p = interactLatched && InputEnabled;
            interactLatched = false;
            return p;
        }

        /// <summary>Drop any buffered presses (e.g. after unpausing or a respawn).</summary>
        public void ClearLatches()
        {
            jumpLatched = interactLatched = pauseLatched = false;
        }

        /// <summary>Pause is read from Update-rate code (works while timeScale is 0).</summary>
        public bool ConsumePause()
        {
            bool p = pauseLatched;
            pauseLatched = false;
            return p;
        }
    }
}
