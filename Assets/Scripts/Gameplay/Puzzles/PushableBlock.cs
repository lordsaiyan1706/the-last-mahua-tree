using MahuaTree.Audio;
using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// A heavy carved block the Traveller can push along the ground (no pulling). Dynamic body
    /// under normal gravity; horizontal speed is only ever set by <see cref="RequestPush"/> and
    /// otherwise brakes to a stop, so the block never slides on its own. Falls back to its start
    /// if it drops out of the world.
    /// </summary>
    [DefaultExecutionOrder(-40)]
    [RequireComponent(typeof(Rigidbody2D), typeof(BoxCollider2D))]
    public sealed class PushableBlock : MonoBehaviour
    {
        [SerializeField] float brake = 40f;
        [SerializeField] float resetBelowY = -12f;
        [SerializeField] LayerMask solidMask = ~0;
        [Tooltip("Scrape sound interval while moving (s).")]
        [SerializeField] float scrapeInterval = 0.35f;

        Rigidbody2D body;
        BoxCollider2D box;
        Vector2 start;
        int pushSteps;
        float scrapeTimer;
        readonly RaycastHit2D[] hits = new RaycastHit2D[6];
        ContactFilter2D filter;

        void Awake()
        {
            body = GetComponent<Rigidbody2D>();
            box = GetComponent<BoxCollider2D>();
            body.bodyType = RigidbodyType2D.Dynamic;
            body.freezeRotation = true;
            body.gravityScale = 3f;
            body.mass = 20f;
            body.interpolation = RigidbodyInterpolation2D.Interpolate;
            body.collisionDetectionMode = CollisionDetectionMode2D.Continuous;
            box.sharedMaterial = new PhysicsMaterial2D("PushableBlock") { friction = 0f, bounciness = 0f };
            start = body.position;
            filter = new ContactFilter2D { useTriggers = false };
            filter.SetLayerMask(solidMask);
        }

        /// <summary>
        /// Called by the player each physics step it pushes. Returns false (and does not move)
        /// if the block is airborne or wedged against something solid.
        /// </summary>
        public bool RequestPush(float velocityX)
        {
            if (!Grounded() || Wedged(Mathf.Sign(velocityX))) return false;
            var v = body.GetVelocity();
            body.SetVelocity(new Vector2(velocityX, v.y));
            pushSteps = 2;
            return true;
        }

        void FixedUpdate()
        {
            var v = body.GetVelocity();
            if (pushSteps > 0)
            {
                pushSteps--;
                scrapeTimer -= Time.fixedDeltaTime;
                if (scrapeTimer <= 0f && Mathf.Abs(v.x) > 0.2f)
                {
                    AudioManager.Play(Sfx.BlockScrape, transform.position);
                    scrapeTimer = scrapeInterval;
                }
            }
            else
            {
                body.SetVelocity(new Vector2(Mathf.MoveTowards(v.x, 0f, brake * Time.fixedDeltaTime), v.y));
            }

            if (body.position.y < resetBelowY) ResetToStart();
        }

        public void ResetToStart()
        {
            body.position = start;
            transform.position = start;
            body.SetVelocity(Vector2.zero);
        }

        bool Grounded() => Cast(Vector2.down, 0.06f, n => n.y > 0.7f);

        bool Wedged(float direction) => Cast(new Vector2(direction, 0f), 0.04f, n => Mathf.Abs(n.x) > 0.7f, ignoreDynamic: true);

        bool Cast(Vector2 direction, float distance, System.Func<Vector2, bool> accept, bool ignoreDynamic = false)
        {
            int count = box.Cast(direction, filter, hits, distance);
            for (int i = 0; i < count; i++)
            {
                var h = hits[i];
                if (h.collider.usedByEffector && direction.y >= 0f) continue;
                // The pusher itself is dynamic and sits behind the block, never in front; other
                // dynamic bodies in front (another block) count as wedged only if they can't move.
                if (ignoreDynamic && h.rigidbody != null && h.rigidbody.bodyType == RigidbodyType2D.Dynamic &&
                    h.rigidbody.GetComponent<PushableBlock>() == null) continue;
                if (accept(h.normal)) return true;
            }
            return false;
        }
    }
}
