using UnityEngine;

namespace MahuaTree.Core
{
    /// <summary>
    /// Editor-visible note on a scene object, used to mark placeholders and spots waiting for a
    /// decision (e.g. "[REVIEW] presence beat"). Has no runtime behaviour.
    /// </summary>
    public sealed class DesignNote : MonoBehaviour
    {
        [TextArea(3, 10)] public string note;

#if UNITY_EDITOR
        void OnDrawGizmos()
        {
            Gizmos.color = new Color(0.84f, 0.63f, 0.24f, 0.9f);
            Gizmos.DrawWireCube(transform.position, new Vector3(0.6f, 0.6f, 0f));
            Gizmos.DrawLine(transform.position + new Vector3(-0.3f, -0.3f), transform.position + new Vector3(0.3f, 0.3f));
        }
#endif
    }
}
