using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;
#if ENABLE_INPUT_SYSTEM
using UnityEngine.InputSystem.UI;
#endif

namespace MahuaTree.UI
{
    /// <summary>
    /// Builds uGUI hierarchies in code with the shared <see cref="UiTheme"/>. Keeping menus in
    /// code avoids fragile hand-authored scene YAML while the project has no Editor in CI.
    /// </summary>
    public static class UiFactory
    {
        public static Font DefaultFont
        {
            get
            {
#if UNITY_2022_2_OR_NEWER
                return Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
#else
                return Resources.GetBuiltinResource<Font>("Arial.ttf");
#endif
            }
        }

        public static void EnsureEventSystem()
        {
            if (Object.FindFirstObjectByType<EventSystem>() != null) return;
            var go = new GameObject("EventSystem", typeof(EventSystem));
#if ENABLE_INPUT_SYSTEM
            go.AddComponent<InputSystemUIInputModule>();
#else
            go.AddComponent<StandaloneInputModule>();
#endif
        }

        public static Canvas CreateCanvas(string name, int sortingOrder, Transform parent = null)
        {
            var go = new GameObject(name, typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            if (parent != null) go.transform.SetParent(parent, false);
            var canvas = go.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvas.sortingOrder = sortingOrder;
            var scaler = go.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920, 1080);
            scaler.matchWidthOrHeight = 0.5f;
            return canvas;
        }

        public static RectTransform CreateRect(string name, Transform parent)
        {
            var go = new GameObject(name, typeof(RectTransform));
            go.transform.SetParent(parent, false);
            return (RectTransform)go.transform;
        }

        public static RectTransform Stretch(this RectTransform rt, float inset = 0f)
        {
            rt.anchorMin = Vector2.zero;
            rt.anchorMax = Vector2.one;
            rt.offsetMin = new Vector2(inset, inset);
            rt.offsetMax = new Vector2(-inset, -inset);
            return rt;
        }

        public static RectTransform Place(this RectTransform rt, Vector2 anchor, Vector2 pivot, Vector2 position, Vector2 size)
        {
            rt.anchorMin = rt.anchorMax = anchor;
            rt.pivot = pivot;
            rt.anchoredPosition = position;
            rt.sizeDelta = size;
            return rt;
        }

        public static Image CreateImage(string name, Transform parent, Sprite sprite, Color fallback, bool sliced = false)
        {
            var rt = CreateRect(name, parent);
            var img = rt.gameObject.AddComponent<Image>();
            img.sprite = sprite;
            img.color = sprite != null ? Color.white : fallback;
            if (sprite != null && sliced && sprite.border != Vector4.zero) img.type = Image.Type.Sliced;
            img.preserveAspect = sprite != null && !sliced;
            return img;
        }

        public static Text CreateText(string name, Transform parent, string text, int size, Color color,
            TextAnchor anchor = TextAnchor.MiddleCenter, Font font = null)
        {
            var rt = CreateRect(name, parent);
            var t = rt.gameObject.AddComponent<Text>();
            t.font = font != null ? font : DefaultFont;
            t.text = text;
            t.fontSize = size;
            t.color = color;
            t.alignment = anchor;
            t.horizontalOverflow = HorizontalWrapMode.Overflow;
            t.verticalOverflow = VerticalWrapMode.Overflow;
            t.raycastTarget = false;
            return t;
        }

        public static Button CreateButton(Transform parent, string label, UiTheme theme, UnityEngine.Events.UnityAction onClick,
            Vector2 size)
        {
            var img = CreateImage(label + "Button", parent, theme.button, theme.bark, true);
            img.rectTransform.sizeDelta = size;
            var button = img.gameObject.AddComponent<Button>();
            var colors = button.colors;
            colors.normalColor = new Color(0.86f, 0.86f, 0.86f, 1f);
            colors.highlightedColor = Color.white;
            colors.pressedColor = new Color(0.75f, 0.7f, 0.6f, 1f);
            colors.disabledColor = new Color(0.5f, 0.5f, 0.5f, 0.5f);
            colors.fadeDuration = 0.08f;
            button.colors = colors;
            button.onClick.AddListener(() => MahuaTree.Audio.AudioManager.Play(MahuaTree.Audio.Sfx.UiClick));
            button.onClick.AddListener(onClick);

            var text = CreateText("Label", img.transform, label, 40, theme.ivory, TextAnchor.MiddleCenter, theme.bodyFont);
            text.rectTransform.Stretch();
            var le = img.gameObject.AddComponent<LayoutElement>();
            le.preferredWidth = size.x;
            le.preferredHeight = size.y;
            return button;
        }

        public static Slider CreateSlider(Transform parent, UiTheme theme, float value, UnityEngine.Events.UnityAction<float> onChanged)
        {
            var root = CreateRect("Slider", parent);
            root.sizeDelta = new Vector2(420, 44);
            var slider = root.gameObject.AddComponent<Slider>();

            var track = CreateImage("Track", root, theme.sliderTrack, new Color(0.1f, 0.08f, 0.06f), true);
            track.rectTransform.Stretch();
            track.rectTransform.offsetMin = new Vector2(0, 12);
            track.rectTransform.offsetMax = new Vector2(0, -12);

            var fillArea = CreateRect("FillArea", root).Stretch();
            fillArea.offsetMin = new Vector2(6, 14);
            fillArea.offsetMax = new Vector2(-6, -14);
            var fill = CreateImage("Fill", fillArea, theme.sliderFill, theme.mustard, true);
            fill.rectTransform.Stretch();

            var handleArea = CreateRect("HandleArea", root).Stretch();
            handleArea.offsetMin = new Vector2(16, 0);
            handleArea.offsetMax = new Vector2(-16, 0);
            var knob = CreateImage("Knob", handleArea, theme.sliderKnob, theme.ivory);
            knob.rectTransform.sizeDelta = new Vector2(44, 44);

            slider.fillRect = fill.rectTransform;
            slider.handleRect = knob.rectTransform;
            slider.targetGraphic = knob;
            slider.minValue = 0f;
            slider.maxValue = 1f;
            slider.value = value;
            slider.onValueChanged.AddListener(onChanged);
            var le = root.gameObject.AddComponent<LayoutElement>();
            le.preferredWidth = 420;
            le.preferredHeight = 44;
            return slider;
        }

        public static Toggle CreateToggle(Transform parent, UiTheme theme, bool value, UnityEngine.Events.UnityAction<bool> onChanged)
        {
            var box = CreateImage("Toggle", parent, theme.toggleBox, theme.bark);
            box.rectTransform.sizeDelta = new Vector2(52, 52);
            var toggle = box.gameObject.AddComponent<Toggle>();
            var check = CreateImage("Check", box.transform, theme.toggleCheck, theme.mustard);
            check.rectTransform.Stretch(8);
            toggle.targetGraphic = box;
            toggle.graphic = check;
            toggle.isOn = value;
            toggle.onValueChanged.AddListener(onChanged);
            var le = box.gameObject.AddComponent<LayoutElement>();
            le.preferredWidth = 52;
            le.preferredHeight = 52;
            return toggle;
        }

        public static VerticalLayoutGroup AddVerticalLayout(GameObject go, float spacing, TextAnchor alignment = TextAnchor.MiddleCenter)
        {
            var v = go.AddComponent<VerticalLayoutGroup>();
            v.spacing = spacing;
            v.childAlignment = alignment;
            v.childControlWidth = false;
            v.childControlHeight = false;
            v.childForceExpandWidth = false;
            v.childForceExpandHeight = false;
            return v;
        }

        public static HorizontalLayoutGroup AddHorizontalLayout(GameObject go, float spacing, TextAnchor alignment = TextAnchor.MiddleLeft)
        {
            var h = go.AddComponent<HorizontalLayoutGroup>();
            h.spacing = spacing;
            h.childAlignment = alignment;
            h.childControlWidth = false;
            h.childControlHeight = false;
            h.childForceExpandWidth = false;
            h.childForceExpandHeight = false;
            return h;
        }
    }
}
