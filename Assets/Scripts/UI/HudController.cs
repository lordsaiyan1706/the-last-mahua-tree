using System.Collections.Generic;
using MahuaTree.Core;
using MahuaTree.Gameplay;
using UnityEngine;
using UnityEngine.UI;

namespace MahuaTree.UI
{
    /// <summary>
    /// In-game HUD following the reference sheet's "UI Reference": ornamental heart strip
    /// (top-left), flower and feather counters in pill frames, and a round pause button
    /// (top-right). Counters pulse when they change.
    /// </summary>
    public sealed class HudController : MonoBehaviour
    {
        [SerializeField] PlayerHealth health;

        UiTheme theme;
        readonly List<Image> hearts = new List<Image>();
        Text flowerText, featherText;
        RectTransform flowerPill, featherPill;
        float flowerPulse, featherPulse;
        int lastFlowers = -1, lastFeathers = -1;
        Text toastText;
        CanvasGroup toastGroup;
        float toastTimer;

        static HudController instance;

        /// <summary>Show a short message near the bottom of the screen (checkpoint saved, area names).</summary>
        public static void Toast(string message, float seconds = 2.5f)
        {
            if (instance == null || instance.toastText == null) return;
            instance.toastText.text = message;
            instance.toastTimer = seconds;
        }

        void Awake() => instance = this;

        void Start()
        {
            theme = UiTheme.Load();
            UiFactory.EnsureEventSystem();
            if (health == null) health = FindFirstObjectByType<PlayerHealth>();
            Build();
            if (health != null)
            {
                health.HeartsChanged += OnHeartsChanged;
                OnHeartsChanged(health.Hearts, health.MaxHearts);
            }
            GameManager.Instance.ProgressChanged += RefreshCounters;
            RefreshCounters();
        }

        void OnDestroy()
        {
            if (instance == this) instance = null;
            if (health != null) health.HeartsChanged -= OnHeartsChanged;
            if (GameManager.Instance != null) GameManager.Instance.ProgressChanged -= RefreshCounters;
        }

        void Build()
        {
            var canvas = UiFactory.CreateCanvas("HUD", 10, transform);
            var root = canvas.transform;

            // Hearts in an ornamental pill (top-left).
            var heartFrame = UiFactory.CreateImage("HeartFrame", root, theme.pill, new Color(0.1f, 0.08f, 0.06f, 0.85f), true);
            heartFrame.rectTransform.Place(new Vector2(0, 1), new Vector2(0, 1), new Vector2(36, -30), new Vector2(420, 96));
            var heartRow = UiFactory.CreateRect("Hearts", heartFrame.transform).Stretch();
            heartRow.offsetMin = new Vector2(34, 0);
            heartRow.offsetMax = new Vector2(-34, 0);
            UiFactory.AddHorizontalLayout(heartRow.gameObject, 8, TextAnchor.MiddleCenter);

            // Counters (top-right), then the pause button.
            featherPill = Counter(root, "Feathers", theme.featherIcon, new Vector2(-150, -30), out featherText);
            flowerPill = Counter(root, "Flowers", theme.flowerIcon, new Vector2(-380, -30), out flowerText);

            var pause = UiFactory.CreateImage("PauseButton", root, theme.pauseIcon, theme.ivory);
            pause.rectTransform.Place(new Vector2(1, 1), new Vector2(1, 1), new Vector2(-36, -34), new Vector2(88, 88));
            pause.gameObject.AddComponent<Button>().onClick.AddListener(() => GameManager.Instance.SetPaused(true));

            var toast = UiFactory.CreateRect("Toast", root);
            toast.Place(new Vector2(0.5f, 0), new Vector2(0.5f, 0), new Vector2(0, 90), new Vector2(1000, 80));
            toastGroup = toast.gameObject.AddComponent<CanvasGroup>();
            toastGroup.alpha = 0f;
            var divider = UiFactory.CreateImage("Divider", toast, theme.divider, new Color(0, 0, 0, 0));
            divider.rectTransform.Place(new Vector2(0.5f, 0), new Vector2(0.5f, 0.5f), new Vector2(0, -6), new Vector2(520, 32));
            toastText = UiFactory.CreateText("Text", toast, "", 40, theme.ivory, TextAnchor.MiddleCenter, theme.bodyFont);
            toastText.rectTransform.Stretch();
            toastText.gameObject.AddComponent<Shadow>().effectColor = new Color(0, 0, 0, 0.7f);

            hearts.Clear();
            int max = health != null ? health.MaxHearts : 5;
            for (int i = 0; i < max; i++)
            {
                var h = UiFactory.CreateImage("Heart" + i, heartRow, theme.heartFull, theme.terracotta);
                h.rectTransform.sizeDelta = new Vector2(62, 56);
                hearts.Add(h);
            }
        }

        RectTransform Counter(Transform root, string name, Sprite icon, Vector2 position, out Text label)
        {
            var pill = UiFactory.CreateImage(name, root, theme.pill, new Color(0.1f, 0.08f, 0.06f, 0.85f), true);
            pill.rectTransform.Place(new Vector2(1, 1), new Vector2(1, 1), position, new Vector2(210, 88));
            var img = UiFactory.CreateImage("Icon", pill.transform, icon, theme.ivory);
            img.rectTransform.Place(new Vector2(0, 0.5f), new Vector2(0, 0.5f), new Vector2(24, 0), new Vector2(64, 64));
            label = UiFactory.CreateText("Count", pill.transform, "0", 40, theme.ivory, TextAnchor.MiddleLeft, theme.bodyFont);
            label.rectTransform.Place(new Vector2(0, 0.5f), new Vector2(0, 0.5f), new Vector2(100, 0), new Vector2(100, 60));
            return pill.rectTransform;
        }

        void OnHeartsChanged(int current, int max)
        {
            for (int i = 0; i < hearts.Count; i++)
            {
                bool full = i < current;
                hearts[i].sprite = full ? theme.heartFull : theme.heartEmpty;
                if (hearts[i].sprite == null) hearts[i].color = full ? theme.terracotta : new Color(0.3f, 0.25f, 0.2f);
            }
        }

        void RefreshCounters()
        {
            var p = GameManager.Instance.Progress;
            if (lastFlowers >= 0 && p.flowers != lastFlowers) flowerPulse = 1f;
            if (lastFeathers >= 0 && p.feathers != lastFeathers) featherPulse = 1f;
            lastFlowers = p.flowers;
            lastFeathers = p.feathers;
            flowerText.text = p.flowers.ToString();
            featherText.text = p.feathers.ToString();
        }

        void Update()
        {
            toastTimer -= Time.unscaledDeltaTime;
            toastGroup.alpha = Mathf.MoveTowards(toastGroup.alpha, toastTimer > 0f ? 1f : 0f, Time.unscaledDeltaTime * 3f);

            flowerPulse = Mathf.MoveTowards(flowerPulse, 0f, Time.unscaledDeltaTime * 3f);
            featherPulse = Mathf.MoveTowards(featherPulse, 0f, Time.unscaledDeltaTime * 3f);
            flowerPill.localScale = Vector3.one * (1f + 0.15f * Mathf.Sin(flowerPulse * Mathf.PI));
            featherPill.localScale = Vector3.one * (1f + 0.15f * Mathf.Sin(featherPulse * Mathf.PI));
        }
    }
}
