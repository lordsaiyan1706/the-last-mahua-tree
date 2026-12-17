using System.Collections.Generic;
using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Lives on the Traveller. Tracks interactables whose trigger the Traveller is inside,
    /// shows a prompt over the nearest usable one, and handles press and hold interactions.
    /// Interactions only start on the ground in Normal mode; holding keeps the Traveller still.
    /// </summary>
    [RequireComponent(typeof(PlayerController))]
    public sealed class PlayerInteractor : MonoBehaviour
    {
        [SerializeField] SpriteRenderer prompt;
        [SerializeField] float promptBob = 0.08f;

        readonly List<IInteractable> nearby = new List<IInteractable>();
        PlayerController player;
        IInteractable focus;
        IInteractable holding;
        float holdTime;
        float promptAlpha;

        void Awake()
        {
            player = GetComponent<PlayerController>();
            if (prompt != null) prompt.color = new Color(1f, 1f, 1f, 0f);
        }

        void Update()
        {
            if (Time.timeScale == 0f) return;
            nearby.RemoveAll(i => i == null || (i as Object) == null);

            bool canAct = player.Mode == PlayerMode.Normal && player.IsGrounded;
            if (holding != null)
            {
                UpdateHold();
            }
            else
            {
                focus = canAct ? Nearest() : null;
                if (focus != null && player.Input.ConsumeInteract())
                {
                    if (focus.HoldDuration <= 0f)
                    {
                        player.PlayAction(PlayerAnimState.Interact, 0.3f);
                        focus.Interact(player);
                    }
                    else
                    {
                        holding = focus;
                        holdTime = 0f;
                        player.HoldStill = true;
                    }
                }
                else if (focus == null)
                {
                    player.Input.ConsumeInteract(); // don't buffer presses made with nothing in reach
                }
            }
            UpdatePrompt();
        }

        void UpdateHold()
        {
            bool stillValid = nearby.Contains(holding) && holding.CanInteract && player.Mode == PlayerMode.Normal;
            if (!stillValid || !player.Input.InteractHeldNow)
            {
                holding.SetHoldProgress(0f);
                EndHold();
                return;
            }

            holdTime += Time.deltaTime;
            float t = Mathf.Clamp01(holdTime / holding.HoldDuration);
            holding.SetHoldProgress(t);
            player.PlayAction(PlayerAnimState.Interact, 0.15f); // keep the reaching pose while holding
            if (t >= 1f)
            {
                var done = holding;
                EndHold();
                done.Interact(player);
            }
        }

        void EndHold()
        {
            holding = null;
            holdTime = 0f;
            player.HoldStill = false;
        }

        IInteractable Nearest()
        {
            IInteractable best = null;
            float bestDistance = float.MaxValue;
            Vector2 p = transform.position;
            foreach (var i in nearby)
            {
                if (!i.CanInteract) continue;
                float d = Mathf.Abs(i.PromptPosition.x - p.x);
                if (d < bestDistance) { bestDistance = d; best = i; }
            }
            return best;
        }

        void UpdatePrompt()
        {
            if (prompt == null) return;
            var target = holding ?? focus;
            float goal = target != null ? (holding != null ? 0.45f : 1f) : 0f;
            promptAlpha = Mathf.MoveTowards(promptAlpha, goal, Time.deltaTime * 6f);
            prompt.color = new Color(1f, 1f, 1f, promptAlpha);
            if (target != null)
            {
                prompt.transform.position = target.PromptPosition + new Vector2(0f, Mathf.Sin(Time.time * 4f) * promptBob);
            }
        }

        void OnDisable()
        {
            if (holding != null) { holding.SetHoldProgress(0f); EndHold(); }
        }

        void OnTriggerEnter2D(Collider2D other)
        {
            var i = other.GetComponentInParent<IInteractable>();
            if (i != null && !nearby.Contains(i)) nearby.Add(i);
        }

        void OnTriggerExit2D(Collider2D other)
        {
            var i = other.GetComponentInParent<IInteractable>();
            if (i != null) nearby.Remove(i);
        }

#if UNITY_EDITOR
        public void EditorSetup(SpriteRenderer promptRenderer) => prompt = promptRenderer;
#endif
    }
}
