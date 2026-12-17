using System.Collections;
using MahuaTree.Audio;
using UnityEngine;

namespace MahuaTree.Gameplay
{
    /// <summary>
    /// A bridge of roots that grows segment by segment from one side when switched on.
    /// Each child is one segment (sprite + solid collider) and is revealed in hierarchy order.
    /// </summary>
    public sealed class GrowingBridge : MonoBehaviour, ISwitchable
    {
        [SerializeField] float segmentInterval = 0.09f;
        [SerializeField] float segmentGrowTime = 0.22f;
        [Tooltip("Shake the camera lightly as the bridge locks into place.")]
        [SerializeField] float finishTrauma = 0.12f;

        Coroutine growing;

        void Awake()
        {
            foreach (Transform segment in transform) segment.gameObject.SetActive(false);
        }

        public void SetSwitched(bool on, bool instant)
        {
            if (growing != null) { StopCoroutine(growing); growing = null; }
            if (!on || instant)
            {
                foreach (Transform segment in transform)
                {
                    segment.gameObject.SetActive(on);
                    segment.localScale = Vector3.one;
                }
                return;
            }
            growing = StartCoroutine(Grow());
        }

        IEnumerator Grow()
        {
            AudioManager.Play(Sfx.BridgeGrow, transform.position);
            int count = transform.childCount;
            for (int i = 0; i < count; i++)
            {
                var segment = transform.GetChild(i);
                segment.gameObject.SetActive(true);
                StartCoroutine(GrowSegment(segment));
                yield return new WaitForSeconds(segmentInterval);
            }
            yield return new WaitForSeconds(segmentGrowTime);
            MahuaTree.Core.LevelContext.Current?.CameraRig?.AddTrauma(finishTrauma);
            growing = null;
        }

        IEnumerator GrowSegment(Transform segment)
        {
            for (float t = 0f; t < segmentGrowTime; t += Time.deltaTime)
            {
                float k = t / segmentGrowTime;
                float overshoot = 1f + Mathf.Sin(k * Mathf.PI) * 0.12f;
                segment.localScale = new Vector3(Mathf.Lerp(0.3f, 1f, k) * overshoot, Mathf.Lerp(0.1f, 1f, k) * overshoot, 1f);
                yield return null;
            }
            segment.localScale = Vector3.one;
        }
    }
}
