using UnityEngine;

namespace MahuaTree.Environment
{
    /// <summary>Slow, looping camera sway for the title screen so the parallax world breathes.</summary>
    public sealed class CameraDrift : MonoBehaviour
    {
        public Vector2 amplitude = new Vector2(1.2f, 0.25f);
        public Vector2 period = new Vector2(38f, 23f);

        Vector3 origin;

        void Start() => origin = transform.position;

        void LateUpdate()
        {
            float t = Time.unscaledTime;
            transform.position = origin + new Vector3(
                Mathf.Sin(t * 2f * Mathf.PI / period.x) * amplitude.x,
                Mathf.Sin(t * 2f * Mathf.PI / period.y) * amplitude.y, 0f);
        }
    }
}
