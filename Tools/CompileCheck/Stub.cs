// Compile-check only (never part of the Unity project): stands in for the Input System's
// uGUI module, which needs a newer UnityEngine.UI than the NuGet reference provides.
namespace UnityEngine.InputSystem.UI
{
    public class InputSystemUIInputModule : UnityEngine.EventSystems.BaseInputModule
    {
        public override void Process() { }
    }
}
