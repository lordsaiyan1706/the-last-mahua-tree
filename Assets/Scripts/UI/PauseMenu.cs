using MahuaTree.Core;
using MahuaTree.Gameplay;
using UnityEngine;
using UnityEngine.UI;

namespace MahuaTree.UI
{
    /// <summary>Pause overlay: Resume, Return to checkpoint, Settings, Main menu.</summary>
    public sealed class PauseMenu : MonoBehaviour
    {
        UiTheme theme;
        GameObject root;
        GameObject mainPanel;
        GameObject settingsPanel;
        Button resumeButton;

        void Start()
        {
            theme = UiTheme.Load();
            UiFactory.EnsureEventSystem();
            Build();
            GameManager.Instance.PauseChanged += OnPauseChanged;
            OnPauseChanged(GameManager.Instance.IsPaused);
        }

        void OnDestroy()
        {
            if (GameManager.Instance != null) GameManager.Instance.PauseChanged -= OnPauseChanged;
        }

        void Update()
        {
            var level = LevelContext.Current;
            if (level == null || GameManager.Instance.IsTransitioning || GameManager.Instance.PauseBlocked) return;
            if (level.Player.Input.ConsumePause())
            {
                if (settingsPanel != null) CloseSettings();
                else GameManager.Instance.TogglePause();
            }
        }

        void Build()
        {
            var canvas = UiFactory.CreateCanvas("PauseCanvas", 50, transform);
            root = canvas.gameObject;

            var dim = UiFactory.CreateImage("Dim", root.transform, null, new Color(0.06f, 0.05f, 0.04f, 0.72f));
            dim.rectTransform.Stretch();
            dim.raycastTarget = true;

            var panel = UiFactory.CreateImage("PausePanel", root.transform, theme.panel, new Color(0.1f, 0.08f, 0.06f, 0.95f), true);
            panel.rectTransform.Place(new Vector2(0.5f, 0.5f), new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(640, 700));
            var layout = UiFactory.AddVerticalLayout(panel.gameObject, 22);
            layout.padding = new RectOffset(60, 60, 70, 60);
            mainPanel = panel.gameObject;

            var title = UiFactory.CreateText("Title", panel.transform, "Paused", 64, theme.mustard, TextAnchor.MiddleCenter, theme.titleFont);
            title.rectTransform.sizeDelta = new Vector2(500, 90);
            var size = new Vector2(440, 92);
            resumeButton = UiFactory.CreateButton(panel.transform, "Resume", theme, () => GameManager.Instance.SetPaused(false), size);
            UiFactory.CreateButton(panel.transform, "Last checkpoint", theme, () =>
            {
                GameManager.Instance.SetPaused(false);
                GameManager.Instance.RespawnPlayer();
            }, size);
            UiFactory.CreateButton(panel.transform, "Settings", theme, OpenSettings, size);
            UiFactory.CreateButton(panel.transform, "Main menu", theme, () => GameManager.Instance.ReturnToMainMenu(), size);
        }

        void OpenSettings()
        {
            mainPanel.SetActive(false);
            settingsPanel = SettingsPanel.Build(root.transform, theme, CloseSettings);
        }

        void CloseSettings()
        {
            if (settingsPanel != null) Destroy(settingsPanel);
            settingsPanel = null;
            mainPanel.SetActive(true);
            resumeButton.Select();
        }

        void OnPauseChanged(bool paused)
        {
            if (!paused && settingsPanel != null) CloseSettings();
            root.SetActive(paused);
            if (paused) resumeButton.Select();
        }
    }
}
