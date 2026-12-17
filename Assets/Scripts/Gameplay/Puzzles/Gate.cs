using MahuaTree.Audio;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// A bamboo gate that slides by <see cref="openOffset"/> when switched on and back when
    /// switched off. Kinematic body moved with MovePosition so riders and pushers resolve
    /// cleanly. While closing it stops rather than crush anything underneath it.
    /// </summary>
    [RequireComponent(typeof(Rigidbody2D), typeof(BoxCollider2D))]
    public sealed class Gate : MonoBehaviour, ISwitchable
    {
        public Vector2 openOffset = new Vector2(0f, 3.4f);
        public float openSpeed = 3.5f;
        public float closeSpeed = 2.2f;

        Rigidbody2D body;
        BoxCollider2D box;
        Vector2 closedPosition;
        bool open;
        bool moving;
        readonly Collider2D[] blockers = new Collider2D[6];
        ContactFilter2D filter;

        public bool IsOpen => open;

        void Awake()
        {
            body = GetComponent<Rigidbody2D>();
            box = GetComponent<BoxCollider2D>();
            body.bodyType = RigidbodyType2D.Kinematic;
            body.interpolation = RigidbodyInterpolation2D.Interpolate;
            closedPosition = body.position;
            filter = new ContactFilter2D { useTriggers = false };
            filter.NoFilter();
            filter.useTriggers = false;
        }

        public void SetSwitched(bool on, bool instant)
        {
            if (open == on && !instant) return;
            open = on;
            if (instant)
            {
                body.position = Target;
                transform.position = body.position;
                moving = false;
                return;
            }
            moving = true;
            AudioManager.Play(Sfx.GateMove, transform.position);
        }

        Vector2 Target => open ? closedPosition + openOffset : closedPosition;

        void FixedUpdate()
        {
            if (!moving) return;
            float speed = open ? openSpeed : closeSpeed;
            Vector2 next = Vector2.MoveTowards(body.position, Target, speed * Time.fixedDeltaTime);
            if (!open && Blocked(next)) return; // wait for whatever is underneath to move away
            body.MovePosition(next);
            if ((next - Target).sqrMagnitude < 0.0001f) moving = false;
        }

        /// <summary>True if a dynamic body (the Traveller, a block) would be overlapped at <paramref name="position"/>.</summary>
        bool Blocked(Vector2 position)
        {
            Vector2 center = position + (Vector2)(transform.rotation * Vector3.Scale(box.offset, transform.lossyScale));
            Vector2 size = Vector2.Scale(box.size, transform.lossyScale) * 0.98f;
            int count = Physics2D.OverlapBox(center, size, transform.eulerAngles.z, filter, blockers);
            for (int i = 0; i < count; i++)
            {
                var rb = blockers[i].attachedRigidbody;
                if (rb != null && rb != body && rb.bodyType == RigidbodyType2D.Dynamic) return true;
            }
            return false;
        }

        void OnDrawGizmosSelected()
        {
            Gizmos.color = new Color(0.72f, 0.32f, 0.2f);
            Vector3 basePos = Application.isPlaying ? (Vector3)closedPosition : transform.position;
            Gizmos.DrawLine(basePos, basePos + (Vector3)openOffset);
        }
    }
}
