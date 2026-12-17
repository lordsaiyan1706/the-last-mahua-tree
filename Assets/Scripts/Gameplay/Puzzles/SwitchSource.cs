using MahuaTree.Core;
using UnityEngine;
using UnityEngine.Events;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Base for puzzle inputs. Drives every <see cref="ISwitchable"/> in <see cref="targets"/>
    /// (Unity cannot serialize interface references, so targets are MonoBehaviours that
    /// implement it). A persistent source records its puzzle id in the save when switched on
    /// and comes back already on when the scene is reloaded.
    /// </summary>
    public abstract class SwitchSource : MonoBehaviour
    {
        [Tooltip("Unique per scene. Required when Persistent is on.")]
        [SerializeField] protected string puzzleId;
        [Tooltip("Remember 'on' in the save (levers, shrines). Off for momentary inputs like pressure plates.")]
        [SerializeField] protected bool persistent = true;
        [SerializeField] protected MonoBehaviour[] targets = new MonoBehaviour[0];
        public UnityEvent onSwitchedOn;
        public UnityEvent onSwitchedOff;

        public bool IsOn { get; private set; }
        public string PuzzleId => puzzleId;

        protected virtual void Start()
        {
            if (persistent && GameManager.Instance != null && GameManager.Instance.IsPuzzleComplete(puzzleId))
            {
                SetOn(true, true);
                OnRestoredFromSave();
            }
        }

        /// <summary>Called when a saved "on" state is applied at load, after targets are switched.</summary>
        protected virtual void OnRestoredFromSave() { }

        protected void SetOn(bool on, bool instant)
        {
            if (IsOn == on && !instant) return;
            IsOn = on;
            foreach (var t in targets)
            {
                if (t is ISwitchable s) s.SetSwitched(on, instant);
                else if (t != null) Debug.LogWarning($"{name}: target {t.name} does not implement ISwitchable", this);
            }
            if (instant) return;
            if (on)
            {
                if (persistent) GameManager.Instance?.CompletePuzzle(puzzleId);
                onSwitchedOn?.Invoke();
            }
            else
            {
                onSwitchedOff?.Invoke();
            }
        }

#if UNITY_EDITOR
        public void EditorSetupSwitch(string id, bool isPersistent, params MonoBehaviour[] newTargets)
        {
            puzzleId = id;
            persistent = isPersistent;
            targets = newTargets;
        }
#endif
    }
}
