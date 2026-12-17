using UnityEngine;

namespace MahuaTree.Core
{
    /// <summary>
    /// Unity 6 renamed Rigidbody2D.velocity to linearVelocity. These helpers keep the code
    /// compiling (without obsolete warnings) on both Unity 6 and 2022 LTS.
    /// </summary>
    public static class PhysicsCompat
    {
        public static Vector2 GetVelocity(this Rigidbody2D rb)
        {
#if UNITY_6000_0_OR_NEWER
            return rb.linearVelocity;
#else
            return rb.velocity;
#endif
        }

        public static void SetVelocity(this Rigidbody2D rb, Vector2 v)
        {
#if UNITY_6000_0_OR_NEWER
            rb.linearVelocity = v;
#else
            rb.velocity = v;
#endif
        }
    }
}
