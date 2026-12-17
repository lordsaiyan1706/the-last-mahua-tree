using MahuaTree.Player;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Something the Traveller can use with the Interact button (E / J / gamepad West).
    /// Implementers need a trigger collider so <see cref="PlayerInteractor"/> can find them.
    /// </summary>
    public interface IInteractable
    {
        /// <summary>False hides the prompt (e.g. a lever that can only be pulled once).</summary>
        bool CanInteract { get; }

        /// <summary>Seconds the button must be held. 0 means a single press.</summary>
        float HoldDuration { get; }

        /// <summary>World position of the button prompt.</summary>
        Vector2 PromptPosition { get; }

        /// <summary>Called on press, or when a hold completes.</summary>
        void Interact(PlayerController player);

        /// <summary>Hold progress 0..1 while the button is held; 0 again if the hold is released early.</summary>
        void SetHoldProgress(float progress);
    }
}
