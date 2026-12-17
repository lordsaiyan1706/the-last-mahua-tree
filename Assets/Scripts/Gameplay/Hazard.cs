using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>Damages the Traveller on contact (thorn brambles, falling debris). Works as trigger or solid.</summary>
    [RequireComponent(typeof(Collider2D))]
    public sealed class Hazard : MonoBehaviour
    {
        [SerializeField] int damage = 1;

        Collider2D area;

        void Awake() => area = GetComponent<Collider2D>();

        void OnTriggerStay2D(Collider2D other) => Hit(other);
        void OnCollisionStay2D(Collision2D collision) => Hit(collision.collider);

        void Hit(Collider2D other)
        {
            if (!other.TryGetComponent(out PlayerHealth health)) return;
            // Knock back away from the nearest point of the hazard, not its centre (long bramble strips).
            Vector2 contact = area.ClosestPoint(other.bounds.center);
            health.TakeHit(contact, damage);
        }
    }
}
