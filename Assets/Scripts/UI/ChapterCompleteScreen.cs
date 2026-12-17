using System;
using UnityEngine;
using UnityEngine.UI;

namespace MahuaTree.UI
{
    /// <summary>
    /// Full-screen card shown at the end of a chapter: chapter number and title, flowers and
    /// feathers found out of the scene's total, and a Continue button. Built in code like the
    /// other menus, fading in over the frozen scene.
    /// </summary>
    public sealed class ChapterCompleteScreen : MonoBehaviour
    {
        CanvasGroup group;

        public static ChapterCompleteScreen Show(int chapter, string title, int flowers, int flowerTotal, int feathers,
            int featherTotal, Action onContinue)
        {
            var go = new GameObject("ChapterComplete");
            var screen = go.AddComponent<ChapterCompleteScreen>();
            screen.Build(chapter, title, flowers, flowerTotal, feathers, featherTotal, onContinue);
            return screen;
        }

        void Build(int chapter, string title, int flowers, int flowerTotal, int feathers, int featherTotal, Action onContinue)
        {
            var theme = UiTheme.Load();
            UiFactory.EnsureEventSystem();
            var canvas = UiFactory.CreateCanvas("ChapterCompleteCanvas", 60, transform);
            group = canvas.gameObject.AddComponent<CanvasGroup>();
            group.alpha = 0f;

            var dim = UiFactory.CreateImage("Dim", canvas.transform, null, new Color(0.05f, 0.08f, 0.07f, 0.78f));
            dim.rectTransform.Stretch();
            dim.raycastTarget = true;

            var panel = UiFactory.CreateImage("Panel", canvas.transform, theme.panel, new Color(0.1f, 0.08f, 0.06f, 0.95f), true);
            panel.rectTransform.Place(new Vector2(0.5f, 0.5f), new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(760, 640));
            var layout = UiFactory.AddVerticalLayout(panel.gameObject, 18);
            layout.padding = new RectOffset(60, 60, 64, 60);

            var heading = UiFactory.CreateText("Chapter", panel.transform, $"Chapter {chapter} complete", 40, theme.ivory,
                TextAnchor.MiddleCenter, theme.bodyFont);
            heading.rectTransform.sizeDelta = new Vector2(620, 56);
            var titleText = UiFactory.CreateText("Title", panel.transform, title, 64, theme.mustard, TextAnchor.MiddleCenter, theme.titleFont);
            titleText.rectTransform.sizeDelta = new Vector2(640, 96);

            if (theme.divider != null)
            {
                var divider = UiFactory.CreateImage("Divider", panel.transform, theme.divider, theme.mustard);
                divider.preserveAspect = true;
                divider.rectTransform.sizeDelta = new Vector2(420, 40);
            }

            Row(panel.transform, theme, theme.flowerIcon, "Mahua flowers", $"{flowers} / {flowerTotal}");
            Row(panel.transform, theme, theme.featherIcon, "Feathers", $"{feathers} / {featherTotal}");

            var button = UiFactory.CreateButton(panel.transform, "Continue", theme, () =>
            {
                onContinue?.Invoke();
            }, new Vector2(420, 92));
            button.Select();
        }

        static void Row(Transform parent, UiTheme theme, Sprite icon, string label, string value)
        {
            var row = UiFactory.CreateRect(label + "Row", parent);
            row.sizeDelta = new Vector2(560, 64);
            var h = UiFactory.AddHorizontalLayout(row.gameObject, 18, TextAnchor.MiddleCenter);
            h.childControlWidth = false;
            h.childControlHeight = false;
            var img = UiFactory.CreateImage("Icon", row, icon, theme.mustard);
            img.preserveAspect = true;
            img.rectTransform.sizeDelta = new Vector2(56, 56);
            var text = UiFactory.CreateText("Label", row, label, 38, theme.ivory, TextAnchor.MiddleLeft, theme.bodyFont);
            text.rectTransform.sizeDelta = new Vector2(300, 56);
            var count = UiFactory.CreateText("Value", row, value, 40, theme.mustard, TextAnchor.MiddleRight, theme.bodyFont);
            count.rectTransform.sizeDelta = new Vector2(150, 56);
            var le = row.gameObject.AddComponent<LayoutElement>();
            le.preferredHeight = 64;
            le.preferredWidth = 560;
        }

        void Update()
        {
            if (group != null && group.alpha < 1f) group.alpha = Mathf.MoveTowards(group.alpha, 1f, Time.unscaledDeltaTime * 1.5f);
        }
    }
}
