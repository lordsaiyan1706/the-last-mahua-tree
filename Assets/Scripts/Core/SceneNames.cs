namespace MahuaTree.Core
{
    /// <summary>Scene names used for loading. Scenes must also be in Build Settings (the content builder adds them).</summary>
    public static class SceneNames
    {
        public const string MainMenu = "MainMenu";
        public const string MovementGym = "MovementGym";
        public const string Chapter01 = "Chapter01";

        /// <summary>First playable scene for "New Journey".</summary>
        public const string FirstLevel = Chapter01;

        /// <summary>Scene that follows a chapter, or null when it isn't built yet.</summary>
        public static string AfterChapter(int chapter) => null; // Chapter 2 arrives in a later milestone
    }
}
