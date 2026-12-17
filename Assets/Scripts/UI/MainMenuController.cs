using MahuaTree.Core;
using UnityEngine;
using UnityEngine.UI;

namespace MahuaTree.UI
{
    /// <summary>
    /// Title screen: New Game, Continue (when a save exists), Chapters (locked until
    /// Milestone 4), Settings, Quit. The animated world behind it is a regular scene
    /// (parallax forest + Mahua tree) so the menu feels part of the illustrated world.
    /// </summary>
    public sealed class MainMenuController : MonoBehaviour
    {
        UiTheme theme;
        GameObject root;
        GameObject menuColumn;
        GameObject settingsPanel;
        Button firstButton;
        CanvasGroup group;
        float reveal;

        void Start()
        {
            theme = UiTheme.Load();
            UiFactory.EnsureEventSystem();
            Time.timeScale = 1f;
            Build();
        }

        void Build()
        {
            var canvas = UiFactory.CreateCanvas("MainMenuCanvas", 5, transform);
            root = canvas.gameObject;
            group = root.AddComponent<CanvasGroup>();
            group.alpha = 0f;

            // Left-side vignette so text stays readable over the painted scene.
            var shade = UiFactory.CreateImage("Shade", root.transform, null, new Color(0.08f, 0.06f, 0.05f, 0.55f));
            shade.rectTransform.anchorMin = new Vector2(0, 0);
            shade.rectTransform.anchorMax = new Vector2(0.42f, 1);
            shade.rectTransform.offsetMin = shade.rectTransform.offsetMax = Vector2.zero;

            var title = UiFactory.CreateText("Title", root.transform, "The Last\nMahua Tree", 120, theme.ivory, TextAnchor.UpperLeft, theme.titleFont);
            title.rectTransform.Place(new Vector2(0, 1), new Vector2(0, 1), new Vector2(120, -110), new Vector2(900, 300));
            title.lineSpacing = 0.9f;
            var outline = title.gameObject.AddComponent<Outline>();
            outline.effectColor = new Color(0.1f, 0.06f, 0.03f, 0.8f);
            outline.effectDistance = new Vector2(3, -3);

            var subtitle = UiFactory.CreateText("Subtitle", root.transform, "A journey through a forest that is forgetting itself",
                34, theme.mustard, TextAnchor.UpperLeft, theme.bodyFont);
            subtitle.rectTransform.Place(new Vector2(0, 1), new Vector2(0, 1), new Vector2(126, -420), new Vector2(900, 50));

            var column = UiFactory.CreateRect("Buttons", root.transform);
            column.Place(new Vector2(0, 0), new Vector2(0, 0), new Vector2(120, 110), new Vector2(480, 520));
            UiFactory.AddVerticalLayout(column.gameObject, 18, TextAnchor.LowerLeft);
            menuColumn = column.gameObject;

            var gm = GameManager.Instance;
            var size = new Vector2(440, 92);
            Button continueButton = null;
            if (gm.HasSave)
                continueButton = UiFactory.CreateButton(column, "Continue", theme, () => gm.ContinueGame(), size);
            var newGame = UiFactory.CreateButton(column, "New Journey", theme, () => gm.NewGame(), size);
            var chapters = UiFactory.CreateButton(column, "Chapters", theme, () => { }, size);
            chapters.interactable = false; // unlocked once chapter completion exists (Milestone 4)
            UiFactory.CreateButton(column, "Settings", theme, OpenSettings, size);
            UiFactory.CreateButton(column, "Quit", theme, Quit, size);
            firstButton = continueButton != null ? continueButton : newGame;
            firstButton.Select();

            var credit = UiFactory.CreateText("Credit", root.transform,
                "Inspired by Gond art traditions  ·  Milestone 1 build  ·  placeholder art",
                24, new Color(0.91f, 0.85f, 0.72f, 0.6f), TextAnchor.LowerRight, theme.bodyFont);
            credit.rectTransform.Place(new Vector2(1, 0), new Vector2(1, 0), new Vector2(-40, 30), new Vector2(1200, 40));
        }

        void Update()
        {
            if (reveal < 1f)
            {
                reveal = Mathf.Min(1f, reveal + Time.unscaledDeltaTime / 1.2f);
                group.alpha = Mathf.SmoothStep(0f, 1f, reveal);
            }
        }

        void OpenSettings()
        {
            menuColumn.SetActive(false);
            settingsPanel = SettingsPanel.Build(root.transform, theme, () =>
            {
                Destroy(settingsPanel);
                settingsPanel = null;
                menuColumn.SetActive(true);
                firstButton.Select();
            });
        }

        static void Quit()
        {
#if UNITY_EDITOR
            UnityEditor.EditorApplication.isPlaying = false;
#else
            Application.Quit();
#endif
        }
    }
}
