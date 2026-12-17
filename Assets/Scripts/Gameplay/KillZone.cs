using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>Bottomless pits / out-of-bounds. Returns the Traveller to the last checkpoint.</summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class KillZone : MonoBehaviour
    {
        void Awake() => GetComponent<Collider2D>().isTrigger = true;

        void OnTriggerEnter2D(Collider2D other)
        {
            if (other.TryGetComponent(out PlayerHealth health)) health.FellOut();
        }
    }
}
