namespace MahuaTree.Core
{
    /// <summary>Scene names used for loading. Scenes must also be in Build Settings (the Milestone 1 builder adds them).</summary>
    public static class SceneNames
    {
        public const string MainMenu = "MainMenu";
        public const string MovementGym = "MovementGym";

        /// <summary>First playable scene for "New Game". Switches to Chapter01 in Milestone 2.</summary>
        public const string FirstLevel = MovementGym;
    }
}
