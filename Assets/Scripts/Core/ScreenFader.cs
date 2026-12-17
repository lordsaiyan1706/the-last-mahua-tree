using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace MahuaTree.Core
{
    /// <summary>Full-screen fade overlay used for scene transitions and respawns. Built in code, survives scene loads.</summary>
    public sealed class ScreenFader : MonoBehaviour
    {
        static readonly Color FadeColor = new Color32(0x1A, 0x13, 0x0F, 0xFF); // deep bark

        CanvasGroup group;

        public bool IsFading { get; private set; }

        public static ScreenFader Create(Transform parent)
        {
            var go = new GameObject("ScreenFader", typeof(Canvas), typeof(GraphicRaycaster), typeof(CanvasGroup));
            go.transform.SetParent(parent, false);
            var canvas = go.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvas.sortingOrder = 1000;

            var image = new GameObject("Overlay", typeof(RectTransform), typeof(Image));
            image.transform.SetParent(go.transform, false);
            var rt = (RectTransform)image.transform;
            rt.anchorMin = Vector2.zero;
            rt.anchorMax = Vector2.one;
            rt.offsetMin = rt.offsetMax = Vector2.zero;
            image.GetComponent<Image>().color = FadeColor;

            var fader = go.AddComponent<ScreenFader>();
            fader.group = go.GetComponent<CanvasGroup>();
            fader.SetAlpha(0f);
            return fader;
        }

        public void SetAlpha(float a)
        {
            group.alpha = a;
            group.blocksRaycasts = a > 0.01f;
        }

        public IEnumerator FadeTo(float target, float duration)
        {
            IsFading = true;
            float start = group.alpha;
            float t = 0f;
            while (t < duration)
            {
                t += Time.unscaledDeltaTime;
                SetAlpha(Mathf.Lerp(start, target, Mathf.SmoothStep(0f, 1f, t / duration)));
                yield return null;
            }
            SetAlpha(target);
            IsFading = false;
        }
    }
}
