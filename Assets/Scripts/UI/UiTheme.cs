using UnityEngine;

namespace MahuaTree.UI
{
    /// <summary>
    /// Shared UI look (ornamental frames, icons, fonts, palette). Loaded from Resources/UiTheme
    /// so code-built UI matches across menus and HUD. Missing sprites fall back to flat colours.
    /// </summary>
    [CreateAssetMenu(fileName = "UiTheme", menuName = "Mahua Tree/UI Theme")]
    public sealed class UiTheme : ScriptableObject
    {
        [Header("Fonts")]
        public Font titleFont;
        public Font bodyFont;

        [Header("Frames (9-sliced)")]
        public Sprite panel;
        public Sprite button;
        public Sprite pill;

        [Header("Icons")]
        public Sprite heartFull;
        public Sprite heartEmpty;
        public Sprite flowerIcon;
        public Sprite featherIcon;
        public Sprite pauseIcon;
        public Sprite divider;

        [Header("Controls")]
        public Sprite sliderTrack;
        public Sprite sliderFill;
        public Sprite sliderKnob;
        public Sprite toggleBox;
        public Sprite toggleCheck;

        [Header("Backgrounds")]
        public Sprite menuBackground;
        public Sprite menuTree;

        [Header("Palette")]
        public Color ivory = new Color32(0xE9, 0xD9, 0xB8, 0xFF);
        public Color mustard = new Color32(0xD6, 0xA2, 0x3C, 0xFF);
        public Color ochre = new Color32(0xC2, 0x8B, 0x38, 0xFF);
        public Color terracotta = new Color32(0xB9, 0x51, 0x32, 0xFF);
        public Color bark = new Color32(0x34, 0x27, 0x1F, 0xFF);
        public Color teal = new Color32(0x15, 0x3C, 0x3B, 0xFF);
        public Color forest = new Color32(0x24, 0x4C, 0x38, 0xFF);

        static UiTheme cached;

        public static UiTheme Load()
        {
            if (cached == null) cached = Resources.Load<UiTheme>("UiTheme");
            if (cached == null) cached = CreateInstance<UiTheme>();
            return cached;
        }
    }
}
