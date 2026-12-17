using MahuaTree.Core;
using UnityEngine;
using UnityEngine.UI;

namespace MahuaTree.UI
{
    /// <summary>Settings shared by the main menu and pause menu. Changes apply live and save on close.</summary>
    public static class SettingsPanel
    {
        public static GameObject Build(Transform parent, UiTheme theme, System.Action onClose)
        {
            var gm = GameManager.Instance;
            var s = gm.Settings;

            var panel = UiFactory.CreateImage("SettingsPanel", parent, theme.panel, new Color(0.1f, 0.08f, 0.06f, 0.95f), true);
            panel.rectTransform.Place(new Vector2(0.5f, 0.5f), new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(900, 680));
            var layout = UiFactory.AddVerticalLayout(panel.gameObject, 26);
            layout.padding = new RectOffset(80, 80, 70, 60);

            var title = UiFactory.CreateText("Title", panel.transform, "Settings", 60, theme.mustard, TextAnchor.MiddleCenter, theme.titleFont);
            title.rectTransform.sizeDelta = new Vector2(700, 80);

            Row(panel.transform, theme, "Master volume", t => UiFactory.CreateSlider(t, theme, s.masterVolume, v => { s.masterVolume = v; gm.ApplySettings(); }));
            Row(panel.transform, theme, "Music", t => UiFactory.CreateSlider(t, theme, s.musicVolume, v => s.musicVolume = v));
            Row(panel.transform, theme, "Effects", t => UiFactory.CreateSlider(t, theme, s.sfxVolume, v => s.sfxVolume = v));
            Row(panel.transform, theme, "Screen shake", t => UiFactory.CreateToggle(t, theme, s.screenShake, v => { s.screenShake = v; gm.ApplySettings(); }));
            Row(panel.transform, theme, "Fullscreen", t => UiFactory.CreateToggle(t, theme, s.fullscreen, v => s.fullscreen = v));

            var back = UiFactory.CreateButton(panel.transform, "Back", theme, () =>
            {
                gm.SaveSettings();
                onClose?.Invoke();
            }, new Vector2(320, 84));
            back.Select();
            return panel.gameObject;
        }

        static void Row(Transform parent, UiTheme theme, string label, System.Func<Transform, Component> control)
        {
            var row = UiFactory.CreateRect(label + "Row", parent);
            row.sizeDelta = new Vector2(740, 60);
            UiFactory.AddHorizontalLayout(row.gameObject, 30, TextAnchor.MiddleLeft);
            var text = UiFactory.CreateText("Label", row, label, 34, theme.ivory, TextAnchor.MiddleLeft, theme.bodyFont);
            text.rectTransform.sizeDelta = new Vector2(290, 60);
            control(row);
        }
    }
}
